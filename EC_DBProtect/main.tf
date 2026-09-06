module "console_instances" {
  source             = "../TerraformModules/EC2_Instance"
  count              = length(var.console_instances)
  subnet_id          = var.console_instances[count.index].subnet_id
  instance_type      = var.console_instances[count.index].instance_type
  ami_image          = var.console_instances[count.index].ami_image
  team_name          = var.tags.Project
  private_ip         = lookup(var.console_instances[count.index], "private_ip", null)
  resource_name      = var.console_instances[count.index].name
  key_pair           = var.console_instances[count.index].key_pair
  volume_options     = lookup(var.console_instances[count.index], "volume_options", [])
  root_options       = lookup(var.console_instances[count.index], "root_options", {})
  security_group_ids = concat([module.console_security_group.id], var.security_group)
  tags = merge(
    { backup_status = lookup(var.console_instances[count.index], "backup_status", "dbprotect_daily_backup") },
    var.tags
  )
}

module "console_security_group" {
  source              = "../TerraformModules/SecurityGroup"
  allowed_cidr_blocks = var.allowed_cidr_blocks
  vpc_id              = var.vpc_id
  team_name           = var.tags.Project
  name                = "DbProtect-consoleSecurityGroup"
  description         = "Security group for DBProtect console server"
  tags                = var.tags

  ingress_rules = [
    {
      description = "SQL Server"
      from_port   = 1433
      to_port     = 1433
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidr_blocks
    },
    {
      description = "SSH"
      from_port   = 22
      to_port     = 22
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
  name   = "dlm-lifecycle-role-dbprotect"
  tags   = var.tags
}

module "dbprotect_backup" {
  source             = "../TerraformModules/DLMPolicy"
  execution_role_arn = module.dlm_lifecycle_role.arn
  name               = "DBProtectDailyBackup"
  target_tag         = "dbprotect_daily_backup"
  tags               = var.tags
  enable             = var.dlm_policy.enable
  createrule         = var.dlm_policy.createrule
  retainrule         = var.dlm_policy.retainrule
}

module "lambda_stop_instances" {
  source        = "../TerraformModules/Lambda/InstanceShutOff"
  function_name = "dbprotect-instance-shutoff"
  instances     = [for inst in module.console_instances : inst.id]
  cron          = var.stop_instance_lambda.cron
  account_id    = var.account_id
  tags          = var.tags
  enable        = var.stop_instance_lambda.enable && length(module.console_instances) > 0
}

module "lambda_start_instances" {
  source        = "../TerraformModules/Lambda/InstanceTurnOn"
  function_name = "dbprotect-instance-turnon"
  instances     = [for inst in module.console_instances : inst.id]
  cron          = var.start_instance_lambda.cron
  account_id    = var.account_id
  tags          = var.tags
  enable        = var.start_instance_lambda.enable && length(module.console_instances) > 0
}
