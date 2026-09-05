module "instance" {
  source                  = "../TerraformModules/EC2_Instance"
  count                   = length(var.instances)
  subnet_id               = var.instances[count.index].subnet_id
  instance_type           = var.instances[count.index].instance_type
  ami_image               = var.instances[count.index].ami_image  # Fixed hyphen to underscore
  team_name               = var.tags.Project
  private_ip              = lookup(var.instances[count.index], "private_ip", null)  # Changed db_instances to instances
  resource_name           = var.instances[count.index].name
  key_pair                = var.instances[count.index].key_pair
  volume_options          = lookup(var.instances[count.index], "volume_options", [])
  root_options            = lookup(var.instances[count.index], "root_options", {})
  security_group_ids      = concat([module.security_group.id], var.security_group)
  tags                    = merge(
    tomap({ backup_status = lookup(var.instances[count.index], "backup_status", null) }),
    var.tags
  )
}

module "security_group" {
    source = "../TerraformModules/SecurityGroup"
    count = var.environment == "development" ? 1 : 0
    vpc_id = var.vpc_id
    team_name = var.team_name
    name = "Tenable_SG"
    description = "Test SG for Tenable"
    ingress = [{
        description = "SSH"
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0./0"]
        ipv6_cidr_blocks = ["::/0"]
    },
    {
        description = "HTTPs"
        from_port = 443
        to_port = 443
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0./0"]
        ipv6_cidr_blocks = ["::/0"]
    },
    {
        description = "HTTPs"
        from_port = 8000
        to_port = 8000
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0./0"]
        ipv6_cidr_blocks = ["::/0"]
    }
    ]
    egress = [{
        from_port = 0
        to_port = 0
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0./0"]
        ipv6_cidr_blocks = ["::/0"]
    }]
}

# Below is how you import security groups into Tenable Sc.


# Back & DLM Policy
module "lambda" {
  source      = "../TerraformModules/Lambda/InstanceShutOff"
  instances   = [module.db_instances[0].id, module.web_instances[0].id, module.services_instances[0].id]
  cron        = var.stop_instance_lambda_cron
  account_id  = var.account_id
  tags        = var.tags
  enable      = var.stop_instance_lambda_enable
}


# Backup Resources: Policy that actually is creating the snapshots.
module "Appname_Backup" {
  source = "../TerraformModules/DLMPolicy"
  execution_role_arn = aws_iam_role.dlm_lifecycle.execution_role_arn
  name = "AppBackup"
  target_tag = "appbackup"
  tags = var.tags
  enable = var.dlm_policy.enable
  createrule = var.dlm_policy.createrule
  retainrule = var.dlm_policy.retainrule
}

# Lambda function to turn on the instances.
module "start_lambda" {
  source = "../TerraformModules/Lambda/InstanceTurnOn"
  instances = [module.web_instances[0].id, module.db_instances[0].id, module.services_instances[0].id]
  cron = var.start_instance_lambda.cron
  account_id = var.account_id
  tags = var.tags
  enable = var.start_instance_lambda.enable
}

#Policy document for assuming IAM role.
data "aws_iam_policy_document" "assume_role" {
    statement {
        effect = "Allow"
        principals {
            type = "service"
            identifiers = ["dlm.amazonaws.com"]
        }
        actions = ["sts:AssumeRole"]
    }
}

# IAM Role used to assume DLM Lifecycle role through policy document.
resource "aws_iam_role" "dlm_lifecycle_role" {
    name = "app_dlm_lifecyle_role"
    assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

# Policy document for underlying actions completed during the DLM lifecycle policy. Allows all necessary Instance, Volume, and Snapshot related actions.
data "aws_iam_policy_document" "dlm_lifecycle" {
    statement {
      effect = "Allow"

      actions = [
        "ec2:CreateSnapshot",
        "ec2:CreateSnapshots",
        "ec2:DeleteSnapshot",
        "ec2:DescribeInstances",
        "ec2:DescribeVolume",
        "ec2:DescribeSnapshots",
      ]

      resources = [""]

    }
    statement {
      effect = "Allow"
      actions = ["ec2:CreateTags"]
      resources = ["arn:aws:ec2:*::snapshot/*"]
    }
}

# IAM role policy creation using role and policy created above.
resource "aws_iam_role_policy" "dlm_lifecycle" {
    name = "dlm-lifecycle-policy-appname"
    role = aws_iam_role.dlm_lifecycle_role.id
    policy = data.aws_iam_policy_document.dlm_lifecycle.json
}

# App Secrets Manager.
# module "secrets_manager" {
#     source = "../TerraformModules/SecretsManager"
#     name = "app-secrets"
#     description = "secrets manager"
#     kms_key_arn = "arn:aws:kms:us-east-xxxxxxxxxx"
#     tags = {
#         Environment = "development"
#     }
#     secret_string = jsonencode({
#         DB_HOST = "db.example.com" #db1
#         DB_USER = "user" #admin
#         DB_PASSWORD = "password" #welcome1

#     })
# }
  