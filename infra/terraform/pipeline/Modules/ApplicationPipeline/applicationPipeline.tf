# Legacy CodeCommit/CodePipeline module. Created only when
# enable_legacy_codecommit_pipelines is true. GitHub Actions is the deploy path.

data "aws_s3_bucket" "artifacts" {
  bucket = var.bucket_id
}

resource "aws_codecommit_repository" "this" {
  repository_name = var.repository_name
  description     = "Source repository for ${var.application_name}"
  tags            = var.tags
}

resource "aws_codebuild_project" "plan" {
  name         = "${var.application_name}-plan"
  service_role = var.build_role_arn
  tags         = var.tags

  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    compute_type = var.plan_environment.compute_type
    image        = var.plan_environment.image
    type         = var.plan_environment.type
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = "BuildSpecs/buildspec-plan.yaml"
  }
}

resource "aws_codebuild_project" "apply" {
  name         = "${var.application_name}-apply"
  service_role = var.build_role_arn
  tags         = var.tags

  artifacts {
    type = "CODEPIPELINE"
  }

  environment {
    compute_type = var.apply_environment.compute_type
    image        = var.apply_environment.image
    type         = var.apply_environment.type
  }

  source {
    type      = "CODEPIPELINE"
    buildspec = "BuildSpecs/buildspec-apply.yaml"
  }
}

resource "aws_codepipeline" "this" {
  name     = "${var.application_name}-pipeline"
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
        RepositoryName = aws_codecommit_repository.this.repository_name
        BranchName     = var.branch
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

  stage {
    name = "Apply"

    action {
      name            = "TerraformApply"
      category        = "Build"
      owner           = "AWS"
      provider        = "CodeBuild"
      version         = "1"
      input_artifacts = ["plan_output"]

      configuration = {
        ProjectName = aws_codebuild_project.apply.name
      }
    }
  }
}
