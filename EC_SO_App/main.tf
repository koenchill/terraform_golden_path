module "instances" {
  count                   = length(var.instances)
  security_group_ids      = setunion([module.apps_security_groups.id, module.org_security_groups.id], var.org_security_groups.id)
  instance_type           = lookup(var.instances[count.index], "instance_type", null)
  resource_name           = lookup(var.instances[count.index], "name", null)
  subnet_id               = var.networking.subnet_id[0]
  private_ip              = lookup(var.instances[count.index], "private_ip", null)
  ami                     = lookup(var.instances[count.index], "ami_image", null)
  volume_options          = lookup(var.instances[count.index], "volume_options", null)
  key_pair                = lookup(var.instances[0], "key_pair", null)
  root_options            = var.instances[0].root_options
  instance_profile        = lookup(var.instances[count.index], "instance_profile", null)  # Safely handle nulls

  # Securely handle tags to avoid exposing sensitive information
  tags = merge(
    tomap({ backup_status = lookup(var.instances[count.index], "backup_status", null) }),
    var.tags
  )
}

# Web Security Group Resource
module "agents_and_services" {
  source      = "../TerraformModules/SecurityGroup"
  vpc_id      = var.networking.vpc_id
  team_name   = var.tags.Project
  name        = "Archer_web_SG"
  description = "web security group for archer"
  ingress_rules = [
    {
      description      = "Allow HTTP traffic"
      from_port        = 80
      to_port          = 80
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },
    {
      description      = "Allow HTTPS traffic"
      from_port        = 443
      to_port          = 443
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },
    {
      description      = "Allow custom port range"
      from_port        = 8000
      to_port          = 8080
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    }
  ]
  
  egress_rules = [
    {
      description      = "Allow all outbound traffic"
      from_port        = 0
      to_port          = 0
      protocol         = "-1"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    }
  ]
}

# Services Security Group Resource
module "services_security_group" {
  source      = "../TerraformModules/SecurityGroup"
  vpc_id      = var.vpc_id
  team_name   = var.tags.Project
  name        = "app_services_SG"
  description = "services security group"

  ingress_rules = [
    {
      description      = "https"
      from_port        = 443
      to_port          = 443
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },
    {
      description      = "smb"
      from_port        = 5666  # Replace with actual variable or value
      to_port          = 5666    # Replace with actual variable or value
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },
    {
      description      = ""
      from_port        = 3389  # Replace with actual variable or value
      to_port          = 3389    # Replace with actual variable or value
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    }
  ]

  egress_rules = [
    {
      description      = "security group"
      from_port        = 4050  # Replace with actual variable or value
      to_port          = 4050    # Replace with actual variable or value
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },
    {
      description      = ""
      from_port        = 685 # Replace with actual variable or value
      to_port          = 685    # Replace with actual variable or value
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    }
  ]
}

# SQL DB Security Group Resource
module "db_security_group" {
  source      = "../TerraformModules/SecurityGroup"
  vpc_id      = var.vpc_id
  team_name   = var.tags.Project
  name        = "db_SG"
  description = "db security group"

  ingress_rules = [
    {
      description      = ""
      from_port        = 120  # Replace with actual variable or value
      to_port          = 120    # Replace with actual variable or value
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },
    {
      description      = ""
      from_port        = 25  # Replace with actual variable or value
      to_port          = 25    # Replace with actual variable or value
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },
    {
      description      = ""
      from_port        = 1521  # Replace with actual variable or value
      to_port          = 1521    # Replace with actual variable or value
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    }
  ]

  egress_rules = [
    {
      description      = ""
      from_port        = 123  # Replace with actual variable or value
      to_port          = 123    # Replace with actual variable or value
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },
    {
      description      = ""
      from_port        = 153  # Replace with actual variable or value
      to_port          = 153    # Replace with actual variable or value
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    }
  ]
}

# Backup Resources
# Lambda Function to shut off server
module "lambda" {
  source     = "../TerraformModules/Lambda/InstanceShutOff"
  instances  = [module.instances[0].id]
  cron       = var.backup.stop_lambda.cron
  account_id = var.account_id
  tags       = var.tags
  enable     = var.backup.stop_lambda.enable
}

# Lambda function to turn on server
module "start_lambda" {
  source     = "../TerraformModules/Lambda/InstanceTurnOn"
  instances  = [module.instances[0].id]
  cron       = var.backup.start_lambda.cron
  account_id = var.account_id
  tags       = var.tags
  enable     = var.start_instance_lambda.enable
}

# Backup Resources
module "app_daily_backup_policy" {
  source              = "../TerraformModules/DLMPolicy"
  execution_role_arn  = aws_iam_role.dlm_lifecycle_role.arn
  name                = "app_daily_backup_policy"
  target_tag          = "daily_backup_policy"
  retainrule          = var.dlm_policy.retainrule
  enable              = var.dlm_policy.enable
  tags                = var.tags
}

# Policy document for assuming IAM role
data "aws_iam_policy_document" "assume_role" { 
  statement {
    effect    = "Allow"
    actions   = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["dlm.amazonaws.com"]
    }
  }
}

# IAM Role used to assume DLM Lifecycle role
resource "aws_iam_role" "dlm_lifecycle_role" {
  name               = "app_dlm_lifecycle_role"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

# Policy document for underlying actions in DLM lifecycle policy
data "aws_iam_policy_document" "dlm_lifecycle" {
  # Allow all necessary instance, volume, and snapshot-related actions
  statement {
    effect    = "Allow"
    actions   = [
      "ec2:CreateSnapshot",
      "ec2:CreateSnapshots",
      "ec2:DeleteSnapshot",
      "ec2:DescribeInstances",
      "ec2:DescribeVolume",
      "ec2:DescribeSnapshots",
    ]
    resources = ["*"]
  }
  
  # Allow creation of tags during DLM lifecycle
  statement {
    effect    = "Allow"
    actions   = ["ec2:CreateTags"]
    resources = ["arn:aws:ec2:*::instance/*"]
  }
}

# IAM role policy creation for DLM lifecycle
resource "aws_iam_role_policy" "dlm_lifecycle" {
  name   = "dlm-lifecycle-policy-appname"
  role   = aws_iam_role.dlm_lifecycle_role.id
  policy = data.aws_iam_policy_document.dlm_lifecycle.json
}

# DLM Lifecycle policy creation with required attributes
resource "aws_dlm_lifecycle_policy" "app_policy" {
  name        = "app_policy"
  description = "Daily backup policy for app instances"
  state       = "ENABLED"
  
  policy_details {
    resource_types = ["VOLUME"]
    
    schedule {
      name = "DailyBackups"
      
      create_rule {
        interval      = 24
        interval_unit = "HOURS"
      }
      
      retain_rule {
        count = var.dlm_policy.retainrule
      }
    }
  }
}

