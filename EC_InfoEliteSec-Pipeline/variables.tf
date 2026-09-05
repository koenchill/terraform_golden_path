data "aws_iam_policy_document" codepipeline {
    statement {
      sid = "SSOCodePipelineAllow"
      actions = [
        "s3:*",
      ]
      resources = [
        "*",
      ]
    }
    statement {
      actions = [
        "iam:PassRole",
      ]
      resources = [
        "*",
      ]
    }
    statement {
      actions = [
        "codecommit:BatchGet*",
        "codecommit:BatchDescribe*",
        "codecommit:Describe*",
        "codecommit:Get*",
        "codecommit:List*",
        "codecommit:GitPull",
        "codecommit:UploadArchive",
        "codecommit:GetBranch",
      ]
      resources = [
        "*",
      ]
    }
    statement {
      actions = [
        "codebuild:StartBuild",
        "codebuild:StopBuild",
        "codebuild:BatchGetBuilds",
      ]
      resources = ["*"]
    }
}

variable "application_pipelines" {
    default = []
}

data "aws_iam_policy_document" "CodeCommitApplicationUser" {
    statement {
        actions = [
            "codecommit:*",
        ]
        resources = [
            "arn:aws:codecommit:us-east-1:757151683573:MediaWiki-Application"
        ]
    }
    statement {
      actions = [
        "codecommit:ListRepositories",
      ]
      resources = ["*"]
    }
}

