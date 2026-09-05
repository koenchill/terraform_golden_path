module "ApplicationPipeline" {
    source = "../Modules/ApplicationPipeline"
    count = length(var.application_pipelines)
    application_name = lookup(var.application_pipelines[count.index], "application_name", null)
    bucket_id = module.state_bucket.id
    repository_name = lookup(var.application_pipelines[count.index], "repository_name", null)
    plan_environment = lookup(var.application_pipelines[count.index], "plan_environment", null)
    apply_environment = lookup(var.application_pipelines[count.index], "apply_environment", null)
    pipeline_role_arn = aws_iam_codepipeline.arn
    build_role_arn = aws_iam_role.codebuild.arn
}

module "DevOpsPipeline" {
    source = "./Modules/DevOpsPipeline"
    bucket_id = module.state_bucket.id
    repository_name = "InfoSecGSS-Pipeline"
    pipeline_role_arn = aws_iam_role.codepipeline.arn
    build_role_arn = aws_iam_role.codebuild.arn
}

module "state_bucket" {
    source = "./Module/S3Bucket"
    bucket_name = "infosecgss-terraform-statefiles"
    version_status = "Enabled"
}

###############################################################################
# Role Declaration for the pipeline and code
#
###############################################################################
resource "aws_iam_role" "codepipeline" {
    description = "Codepipeline Service Role"
    name = "CodePipeline_Role"

assume_role_policy = jsonencode (
    {
        "Version" : "2012-10-17",
        "Statement" : [
            {
                "Effect" : "Allow",
                "Principal" : {
                    "Service" : "codepipeline.amazonaws.com"
                },
                "Action" : "sts:AssumeRole"
            }
        ]

    }
)
inline_policy {
    name = "codepipeline_execute_policy"
    policy = data.aws_iam_policy_document.codepipeline.json
  }
}

resource "aws_iam_role" "codebuild" {
    description = "Role used to manage InfoSec KB and Wiki"
    name = "CodeCommitApplication"
    max_session_duration = 43200

    assume_role_policy = jsonencode(
        {
            "Version" : "2012-10-17",
            "Statement" : [
                {
                    "Effect" : "Allow",
                    "Principal" : {
                        "Federated" : "arn:aws:iam::757151683573:saml-provider/nih_wam_idp"
                    },
                    "Action" : "sts:AssumeRoleWithSAML"

            }

            ]
        }
    )

    inline_policy {
        name = "CodeCommitApplicationUserPolicy"
        policy = data.aws_iam_policy_document.CodeCommitApplicationUser.json
    }
}


