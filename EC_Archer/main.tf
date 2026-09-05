module "db_instances" {
  source                  = "../TerraformModules/EC2_Instance"
  count                   = length(var.db_instances)
  subnet_id               = var.db_instances[count.index].subnet_id
  instance_type           = var.db_instances[count.index].instance_type
  ami-image               = var.db_instances[count.index].ami_image
  team_name               = var.tags.Project
  private_ip              = lookup(var.db_instances[count.index], "private_ip", null)
  resource_name           = var.db_instances[count.index].name
  key_pair                = var.db_instances[count.index].key_pair
  volume_options          = lookup(var.db_instances[count.index], "volume_options", [])
  root_options            = lookup(var.db_instances[count.index], "root_options", {})
  security_group_ids      = concat([module.db_security_group.id], var.security_group)
  tags                    = merge(
    tomap({ backup_status = lookup(var.db_instances[count.index], "backup_status", null) }),
    var.tags
  )
}

module "web_instances" {
  source                  = "../TerraformModules/EC2_Instance"
  count                   = length(var.web_instances)
  subnet_id               = var.web_instances[count.index].subnet_id
  instance_type           = var.web_instances[count.index].instance_type
  ami-image               = var.web_instances[count.index].ami_image
  team_name               = var.tags.Project
  private_ip              = lookup(var.web_instances[count.index], "private_ip", null)
  resource_name           = var.web_instances[count.index].name
  key_pair                = var.web_instances[count.index].key_pair
  volume_options          = lookup(var.web_instances[count.index], "volume_options", [])
  root_options            = lookup(var.web_instances[count.index], "root_options", {})
  security_group_ids      = concat([module.web_security_group.id], var.security_group)
  tags                    = merge(
    tomap({ backup_status = lookup(var.web_instances[count.index], "backup_status", null) }),
    var.tags
  )
}

module "services_instances" {
  source                  = "../TerraformModules/EC2_Instance"
  count                   = length(var.services_instances)
  subnet_id               = var.services_instances[count.index].subnet_id
  instance_type           = var.services_instances[count.index].instance_type
  ami-image               = var.services_instances[count.index].ami_image
  team_name               = var.tags.Project
  private_ip              = lookup(var.services_instances[count.index], "private_ip", null)
  resource_name           = var.services_instances[count.index].name
  key_pair                = var.services_instances[count.index].key_pair
  volume_options          = lookup(var.services_instances[count.index], "volume_options", [])
  root_options            = lookup(var.services_instances[count.index], "root_options", {})
  security_group_ids      = concat([module.services_security_group.id], var.security_group)
  tags                    = merge(
    tomap({ backup_status = lookup(var.services_instances[count.index], "backup_status", null) }),
    var.tags
  )
}

# Web Security Group Resource
module "web_security_group" {
  source      = "../TerraformModules/SecurityGroup"
  vpc_id      = var.vpc_id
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
    },
    {
     description = "Allow traffic on dynamic port"
     from_port   = var.dynamic_port
     to_port     = var.dynamic_port
     protocol    = "tcp"
     cidr_blocks = ["1.1.1.1/32"]  # Change to specific CIDR range if necessary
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

# Backup & Lambda to start & stop instances for SQL-DB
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
    lifecycle {
        prevent_destroy = false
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
module "secrets_manager" {
    source = "../TerraformModules/SecretsManager"
    name = "app-secrets"
    description = "secrets manager"
    kms_key_arn = "arn:aws:kms:us-east-xxxxxxxxxx"
    tags = {
        Environment = "development"
    }
    secret_string = jsonencode({
        DB_HOST = "db.example.com" #db1
        DB_USER = "user" #admin
        DB_PASSWORD = "password" #welcome1

    })
}
  


  

  
