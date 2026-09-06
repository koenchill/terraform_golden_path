module "instances" {
  source             = "../TerraformModules/EC2_Instance"
  count              = length(var.instances)
  security_group_ids = concat([module.app_security_group.id], var.org_security_groups)
  instance_type      = lookup(var.instances[count.index], "instance_type", null)
  resource_name      = lookup(var.instances[count.index], "name", null)
  subnet_id          = var.networking.subnet_id[0]
  private_ip         = lookup(var.instances[count.index], "private_ip", null)
  ami_image          = lookup(var.instances[count.index], "ami_image", null)
  volume_options     = lookup(var.instances[count.index], "volume_options", [])
  key_pair           = lookup(var.instances[count.index], "key_pair", null)
  root_options       = lookup(var.instances[count.index], "root_options", {})
  instance_profile   = lookup(var.instances[count.index], "instance_profile", null)
  team_name          = var.tags.Project
  tags = merge(
    { backup_status = lookup(var.instances[count.index], "backup_status", "daily_backup_policy") },
    var.tags
  )
}

module "app_security_group" {
  source              = "../TerraformModules/SecurityGroup"
  allowed_cidr_blocks = var.allowed_cidr_blocks
  vpc_id              = var.networking.vpc_id
  team_name           = var.tags.Project
  name                = "SO_App_SG"
  description         = "Application security group for SO App"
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
  name   = "so-app-dlm-lifecycle-role"
  tags   = var.tags
}

module "app_daily_backup_policy" {
  source             = "../TerraformModules/DLMPolicy"
  execution_role_arn = module.dlm_lifecycle_role.arn
  name               = "SOAppDailyBackup"
  target_tag         = "daily_backup_policy"
  retainrule         = var.dlm_policy.retainrule
  enable             = var.dlm_policy.enable
  createrule         = var.dlm_policy.createrule
  tags               = var.tags
}

module "lambda_stop_instances" {
  source        = "../TerraformModules/Lambda/InstanceShutOff"
  function_name = "so-app-instance-shutoff"
  instances     = [for inst in module.instances : inst.id]
  cron          = var.backup.stop_lambda.cron
  account_id    = var.account_id
  tags          = var.tags
  enable        = var.backup.stop_lambda.enable && length(module.instances) > 0
}

module "lambda_start_instances" {
  source        = "../TerraformModules/Lambda/InstanceTurnOn"
  function_name = "so-app-instance-turnon"
  instances     = [for inst in module.instances : inst.id]
  cron          = var.backup.start_lambda.cron
  account_id    = var.account_id
  tags          = var.tags
  enable        = var.backup.start_lambda.enable && length(module.instances) > 0
}
