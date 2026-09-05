###############################################################################################################
#
# Broad DLP Infra Code
#
###############################################################################################################

# Application Resources - Enforce

# Module to create Enforce instance within the environment pulled from the respective tfvars file
module "enforce_instances" {
  source                  = "../TerraformModules/EC2_Instance"
  count                   = length(var.enforce_instances)
  subnet_id               = var.enforce_instances[count.index].subnet_id
  instance_type           = var.enforce_instances[count.index].instance_type
  ami-image               = var.enforce_instances[count.index].ami_image
  team_name               = var.tags.Project
  private_ip              = lookup(var.enforce_instances[count.index], "private_ip", null)
  resource_name           = var.enforce_instances[count.index].name
  key_pair                = var.enforce_instances[count.index].key_pair
  volume_options          = lookup(var.enforce_instances[count.index], "volume_options", [])
  root_options            = lookup(var.enforce_instances[count.index], "root_options", {})
  security_group_ids      = concat([module.enforce_security_group.id], var.security_group)
  tags                    = merge(
    tomap({ backup_status = lookup(var.enforce_instances[count.index], "backup_status", null) }), var.tags
  )
}

# Module to create security group for Enforce instance. Allows connections from the on-prem scan engine servers abd the databse server.
module "enforce_security_group" {
  source      = "../TerraformModules/SecurityGroup"
  vpc_id      = var.vpc_id
  team_name   = var.tags.Project
  name        = "BroadcomDLP-enforceSecurityGroup"
  description = "Security group for BroadcomDLP Enforcer Server"

  ingress = [
    {
      description      = "Enforce to db"
      from_port        = 1433
      to_port          = 1433
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },
    {
      description      = "SSH access"
      from_port        = 22
      to_port          = 22
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    }
  ]

  egress = [
    {
      from_port        = 0
      to_port          = 0
      protocol         = "-1"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    }
  ]
}

# Data Resources
# This is the RDS instance that is created for the application which holds the information to run the application.

module "rds" {
    source = "../TerraformModules/RDS"
    # Identifiers
    name = var.rds.name
    identifier = var.rds.identifier
    username = var.rds.username
    tags = var.tags
    # Networking
    security_group_ids = [module.db_security_group.id]
    subnets = var.network.subnets
    multi_az = var.rds.multi_az
    # Engine
    instance_class = var.rds.instance_class
    engine = var.rds.engine.type
    engine_version = var.rds.engine.version
    license_model = var.rds.license_model
    # Storage
    allocated_storage = var.rds.storage.allocated_storage
    max_allocated_storage = var.rds.storage.max_allocated_storage
    backup_retention_period = var.rds.storage.backup_retention_period
    # Monitoring
    monitoring_interval = var.rds.monitoring_monitoring_interval
    enabled_cloudwatch_logs_exports = var.rds.monitoring.enabled_cloudwatch_logs_exports 
}

# Module to create security group for database instance that only allows access to and from the enforcer.
module "db_security_group" {
    source = "../TerraformModules/SecurityGroup"
    vpc_id      = var.vpc_id
    team_name   = var.tags.Project
    name        = "BroadcomDLP-DBSecurityGroup"
    description = "Security group for BroadcomDLP Database Server"
    ingress = [
        {
            description = "to db server DNS"
            from_port = 53
            to_port = 53
            protocol = "tcp"
            cidr_blocks = ["0.0.0.0/0"]
            ipv6_cidr_blocks = ["::/0"]
        },{
            description = "Communication from enforce to database"
            from_port = 1433
            to_port = 1433
            protocol = "tcp"
            cidr_blocks = ["${var.enforce_instances[0].private_ip}/32"]
            ipv6_cidr_blocks = ["::/0"]
        },{
            description      = "SSH access"
            from_port        = 22
            to_port          = 22
            protocol         = "tcp"
            cidr_blocks      = ["0.0.0.0/0"]
            ipv6_cidr_blocks = ["::/0"]
        },{
            description      = "HTTPS"
            from_port        = 443
            to_port          = 443
            protocol         = "tcp"
            cidr_blocks      = ["0.0.0.0/0"]
            ipv6_cidr_blocks = ["::/0"]
        },{
            description      = "RDP"
            from_port        = 3389
            to_port          = 3389
            protocol         = "tcp"
            cidr_blocks      = ["0.0.0.0/0"]
            ipv6_cidr_blocks = ["::/0"]
        },{
            description      = "SMB"
            from_port        = 445
            to_port          = 445
            protocol         = "tcp"
            cidr_blocks      = ["0.0.0.0/0"]
            ipv6_cidr_blocks = ["::/0"]
        }
    ]
    egress = [{
        from_port        = 0
        to_port          = 0
        protocol         = "-1"
        cidr_blocks      = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
    }]  
}

# Backup Resources

# Module to create DLM policy for daily backups of the enforcer instance.
module "BroadcomDLP_Backup" {
    source = "../TerraformModules/DLMPolicy"
    execution_role_arn = aws_iam_role.dlm_lifecycle_role.arn
    name = "BroadcomDLPDailyBackup"
    target_tag = "broadcomdlp_daily_backup"
    tags = var.tags
    retainrule = var.backup.dlm_policy.retainrule
}

# Lambda Function to shut off server
module "lambda_stop_instances" {
    source = "../TerraformModules/Lambda/InstanceShutOff"
    instances = [module.enforce_instance[0].id]
    cron = var.backup.stop_lambda.cron // 2am EST
    account_id = var.account_id
    tags = var.tags
    enable = var.backup.stop_lambda.enable
}

# Lambda Function to turn on server
module "lambda_start_instances" {
    source = "../TerraformModules/Lambda/InstanceTurnOn"
    instances = [module.enforce_instance[0].id]
    cron = var.backup.start_lambda.cron // 3am EST
    account_id = var.account_id
    tags = var.tags
    enable = var.backup.start_lambda.enable
}

###################################################################################################
# Permissions

# Policy document for assuming IAM role.
data "aws_iam_policy_document" "assume_role" {
    statement {
      effect = "Allow"
      principals {
        type = "Service"
        identifiers = ["dlm.amazonaws.com"]
      }
      actions = ["sts:AssumeRole"]
    }
}

# IAM Role used to assume DLM Lifecycle role through policy document
resource "aws_iam_role" "dlm_lifecycle_role" {
    name = "dlm-lifecycle-role-broadcomdlp"
    assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

# Policy document for underlying.
data "aws_iam_policy_document" "dlm_policy" {
    # Allow all necessary Instance, Volume, and Snapshot related actions.
    statement {
        effect = "Allow"

        actions = [
            "ec2:CreateSnapshot",
            "ec2:CreateSnapshots",
            "ec2:DeleteSnapshot",
            "ec2:DescribeInstances",
            "ec2:DescribeVolumes",
            "ec2:DescribeSnapshots",
        ]

        resources = ["*"]
    }
    #   Allow creating tags during the DLM lifecycle creation process.
    statement {
      effect = "Allow"
      actions = ["ec2:CreateTags"]
      resources = ["arn:aws:ec2:*::snapshot/*"]
    }
}

# IAM role policy creation using role and policy created above.
resource "aws_iam_role_policy" "dlm_lifecylce" {
    name = "dlm-lifecycle-policy"
    role = aws_iam_role.dlm_lifecycle_role.id
    policy = data.aws_iam_policy_document.dlm_lifecycle.json
}