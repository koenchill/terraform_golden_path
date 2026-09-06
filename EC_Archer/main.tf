locals {
  instance_ids = concat(
    [for inst in module.db_instances : inst.id],
    [for inst in module.web_instances : inst.id],
    [for inst in module.services_instances : inst.id]
  )
}

module "db_instances" {
  source             = "../TerraformModules/EC2_Instance"
  count              = length(var.db_instances)
  subnet_id          = var.db_instances[count.index].subnet_id
  instance_type      = var.db_instances[count.index].instance_type
  ami_image          = var.db_instances[count.index].ami_image
  team_name          = var.tags.Project
  private_ip         = lookup(var.db_instances[count.index], "private_ip", null)
  resource_name      = var.db_instances[count.index].name
  key_pair           = var.db_instances[count.index].key_pair
  volume_options     = lookup(var.db_instances[count.index], "volume_options", [])
  root_options       = lookup(var.db_instances[count.index], "root_options", {})
  security_group_ids = concat([module.db_security_group.id], var.security_group)
  tags = merge(
    { backup_status = lookup(var.db_instances[count.index], "backup_status", "appbackup") },
    var.tags
  )
}

module "web_instances" {
  source             = "../TerraformModules/EC2_Instance"
  count              = length(var.web_instances)
  subnet_id          = var.web_instances[count.index].subnet_id
  instance_type      = var.web_instances[count.index].instance_type
  ami_image          = var.web_instances[count.index].ami_image
  team_name          = var.tags.Project
  private_ip         = lookup(var.web_instances[count.index], "private_ip", null)
  resource_name      = var.web_instances[count.index].name
  key_pair           = var.web_instances[count.index].key_pair
  volume_options     = lookup(var.web_instances[count.index], "volume_options", [])
  root_options       = lookup(var.web_instances[count.index], "root_options", {})
  security_group_ids = concat([module.web_security_group.id], var.security_group)
  tags = merge(
    { backup_status = lookup(var.web_instances[count.index], "backup_status", "appbackup") },
    var.tags
  )
}

module "services_instances" {
  source             = "../TerraformModules/EC2_Instance"
  count              = length(var.services_instances)
  subnet_id          = var.services_instances[count.index].subnet_id
  instance_type      = var.services_instances[count.index].instance_type
  ami_image          = var.services_instances[count.index].ami_image
  team_name          = var.tags.Project
  private_ip         = lookup(var.services_instances[count.index], "private_ip", null)
  resource_name      = var.services_instances[count.index].name
  key_pair           = var.services_instances[count.index].key_pair
  volume_options     = lookup(var.services_instances[count.index], "volume_options", [])
  root_options       = lookup(var.services_instances[count.index], "root_options", {})
  security_group_ids = concat([module.services_security_group.id], var.security_group)
  tags = merge(
    { backup_status = lookup(var.services_instances[count.index], "backup_status", "appbackup") },
    var.tags
  )
}

module "web_security_group" {
  source              = "../TerraformModules/SecurityGroup"
  allowed_cidr_blocks = var.allowed_cidr_blocks
  vpc_id              = var.vpc_id
  team_name           = var.tags.Project
  name                = "Archer_web_SG"
  description         = "Web security group for Archer"
  tags                = var.tags

  ingress_rules = [
    {
      description = "HTTP"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "HTTPS"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "Application ports"
      from_port   = 8000
      to_port     = 8080
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "Dynamic application port"
      from_port   = var.dynamic_port
      to_port     = var.dynamic_port
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]

  egress_rules = [
    {
      description = "Allow all outbound"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}

module "services_security_group" {
  source              = "../TerraformModules/SecurityGroup"
  allowed_cidr_blocks = var.allowed_cidr_blocks
  vpc_id              = var.vpc_id
  team_name           = var.tags.Project
  name                = "Archer_services_SG"
  description         = "Services security group for Archer"
  tags                = var.tags

  ingress_rules = [
    {
      description = "HTTPS"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "NRPE"
      from_port   = 5666
      to_port     = 5666
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "RDP"
      from_port   = 3389
      to_port     = 3389
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidr_blocks
    }
  ]

  egress_rules = [
    {
      description = "Allow all outbound"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}

module "db_security_group" {
  source              = "../TerraformModules/SecurityGroup"
  allowed_cidr_blocks = var.allowed_cidr_blocks
  vpc_id              = var.vpc_id
  team_name           = var.tags.Project
  name                = "Archer_db_SG"
  description         = "Database security group for Archer"
  tags                = var.tags

  ingress_rules = [
    {
      description = "SMTP"
      from_port   = 25
      to_port     = 25
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidr_blocks
    },
    {
      description = "Oracle"
      from_port   = 1521
      to_port     = 1521
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidr_blocks
    }
  ]

  egress_rules = [
    {
      description = "Allow all outbound"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]
}

module "dlm_lifecycle_role" {
  source = "../TerraformModules/DLMLifecycleRole"
  name   = "archer-dlm-lifecycle-role"
  tags   = var.tags
}

module "archer_backup" {
  source             = "../TerraformModules/DLMPolicy"
  execution_role_arn = module.dlm_lifecycle_role.arn
  name               = "ArcherBackup"
  target_tag         = "appbackup"
  tags               = var.tags
  enable             = var.dlm_policy.enable
  createrule         = var.dlm_policy.createrule
  retainrule         = var.dlm_policy.retainrule
}

module "lambda_stop_instances" {
  source        = "../TerraformModules/Lambda/InstanceShutOff"
  function_name = "archer-instance-shutoff"
  instances     = local.instance_ids
  cron          = var.stop_instance_lambda.cron
  account_id    = var.account_id
  tags          = var.tags
  enable        = var.stop_instance_lambda.enable && length(local.instance_ids) > 0
}

module "lambda_start_instances" {
  source        = "../TerraformModules/Lambda/InstanceTurnOn"
  function_name = "archer-instance-turnon"
  instances     = local.instance_ids
  cron          = var.start_instance_lambda.cron
  account_id    = var.account_id
  tags          = var.tags
  enable        = var.start_instance_lambda.enable && length(local.instance_ids) > 0
}

module "secrets_manager" {
  source        = "../TerraformModules/SecretsManager"
  count         = length(var.app_secrets) > 0 ? 1 : 0
  name          = "archer-app-secrets"
  description   = "Archer application secrets"
  kms_key_arn   = var.kms_key_arn
  tags          = var.tags
  secret_string = jsonencode(var.app_secrets)
}
