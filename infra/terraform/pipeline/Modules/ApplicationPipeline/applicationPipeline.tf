locals {
  name_prefix = replace(replace(var.application_name, " ", "-"), "_", "-")
}

data "aws_s3_bucket" "artifacts" {
  bucket = var.bucket_id
}

resource "aws_codecommit_repository" "this" {
  repository_name = var.repository_name
  description     = "Source repository for ${var.application_name}"
  tags            = var.tags
}

resource "aws_cloudwatch_log_group" "plan" {
  name              = "/codebuild/${local.name_prefix}-plan"
  retention_in_days = 30
  tags              = var.tags
}

resource "aws_cloudwatch_log_group" "apply" {
  name              = "/codebuild/${local.name_prefix}-apply"
  retention_in_days = 30
  tags              = var.tags
}

resource "aws_codebuild_project" "plan" {
  name           = "${local.name_prefix}-plan"
  service_role   = var.build_role_arn
  encryption_key = null
  tags           = var.tags

  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    compute_type                = var.plan_environment.compute_type
    image                       = var.plan_environment.image
    type                        = var.plan_environment.type
    image_pull_credentials_type = "CODEBUILD"
    privileged_mode             = false

    environment_variable {
      name  = "TF_IN_AUTOMATION"
      value = "true"
    }

    environment_variable {
      name  = "APPLICATION_NAME"
      value = var.application_name
    }
  }

  logs_config {
    cloudwatch_logs {
      group_name = aws_cloudwatch_log_group.plan.name
    }
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = "BuildSpecs/buildspec-plan.yaml"
  }
}

resource "aws_codebuild_project" "apply" {
  name         = "${local.name_prefix}-apply"
  service_role = var.build_role_arn
  tags         = var.tags

  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    compute_type                = var.apply_environment.compute_type
    image                       = var.apply_environment.image
    type                        = var.apply_environment.type
    image_pull_credentials_type = "CODEBUILD"
    privileged_mode             = false

    environment_variable {
      name  = "TF_IN_AUTOMATION"
      value = "true"
    }

    environment_variable {
      name  = "APPLICATION_NAME"
      value = var.application_name
    }
  }

  logs_config {
    cloudwatch_logs {
      group_name = aws_cloudwatch_log_group.apply.name
    }
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = "BuildSpecs/buildspec-apply.yaml"
  }
}

resource "aws_codepipeline" "this" {
  name     = "${local.name_prefix}-pipeline"
  role_arn = var.pipeline_role_arn
  tags     = var.tags

  artifact_store {
    location = data.aws_s3_bucket.artifacts.bucket
    type     = "S3"
  }

  stage {
    name = "Source"

    action {
      name             = "Source"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeCommit"
      version          = "1"
      output_artifacts = ["source_output"]

      configuration = {
        RepositoryName       = aws_codecommit_repository.this.repository_name
        BranchName           = var.branch
        PollForSourceChanges = "true"
      }
    }
  }

  stage {
    name = "Plan"

    action {
      name             = "TerraformPlan"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output"]
      output_artifacts = ["plan_output"]

      configuration = {
        ProjectName = aws_codebuild_project.plan.name
      }
    }
  }

  dynamic "stage" {
    for_each = var.enable_manual_approval ? [1] : []
    content {
      name = "Approve"

      action {
        name     = "ManualApproval"
        category = "Approval"
        owner    = "AWS"
        provider = "Manual"
        version  = "1"

        configuration = {
          CustomData = "Review the Terraform plan for ${var.application_name} before apply."
        }
      }
    }
  }

  stage {
    name = "Apply"

    action {
      name            = "TerraformApply"
      category        = "Build"
      owner           = "AWS"
      provider        = "CodeBuild"
      version         = "1"
      input_artifacts = ["source_output", "plan_output"]

      configuration = {
        ProjectName   = aws_codebuild_project.apply.name
        PrimarySource = "source_output"
      }
    }
  }
}
