module "enforce_instances" {
  source             = "../TerraformModules/EC2_Instance"
  count              = length(var.enforce_instances)
  subnet_id          = var.enforce_instances[count.index].subnet_id
  instance_type      = var.enforce_instances[count.index].instance_type
  ami_image          = var.enforce_instances[count.index].ami_image
  team_name          = var.tags.Project
  private_ip         = lookup(var.enforce_instances[count.index], "private_ip", null)
  resource_name      = var.enforce_instances[count.index].name
  key_pair           = var.enforce_instances[count.index].key_pair
  volume_options     = lookup(var.enforce_instances[count.index], "volume_options", [])
  root_options       = lookup(var.enforce_instances[count.index], "root_options", {})
  security_group_ids = concat([module.enforce_security_group.id], var.security_group)
  tags = merge(
    { backup_status = lookup(var.enforce_instances[count.index], "backup_status", "broadcomdlp_daily_backup") },
    var.tags
  )
}

module "enforce_security_group" {
  source              = "../TerraformModules/SecurityGroup"
  allowed_cidr_blocks = var.allowed_cidr_blocks
  vpc_id              = var.vpc_id
  team_name           = var.tags.Project
  name                = "BroadcomDLP-enforceSecurityGroup"
  description         = "Security group for Broadcom DLP Enforce server"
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

module "db_security_group" {
  source              = "../TerraformModules/SecurityGroup"
  allowed_cidr_blocks = var.allowed_cidr_blocks
  vpc_id              = var.vpc_id
  team_name           = var.tags.Project
  name                = "BroadcomDLP-DBSecurityGroup"
  description         = "Security group for Broadcom DLP database"
  tags                = var.tags

  ingress_rules = concat(
    [
      {
        description = "DNS"
        from_port   = 53
        to_port     = 53
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      },
      {
        description = "SSH"
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = var.allowed_cidr_blocks
      },
      {
        description = "HTTPS"
        from_port   = 443
        to_port     = 443
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
      },
      {
        description = "RDP"
        from_port   = 3389
        to_port     = 3389
        protocol    = "tcp"
        cidr_blocks = var.allowed_cidr_blocks
      },
      {
        description = "SMB"
        from_port   = 445
        to_port     = 445
        protocol    = "tcp"
        cidr_blocks = var.allowed_cidr_blocks
      }
    ],
    length(var.enforce_instances) > 0 && lookup(var.enforce_instances[0], "private_ip", null) != null ? [
      {
        description = "SQL Server from Enforce"
        from_port   = 1433
        to_port     = 1433
        protocol    = "tcp"
        cidr_blocks = ["${var.enforce_instances[0].private_ip}/32"]
      }
      ] : [
      {
        description = "SQL Server"
        from_port   = 1433
        to_port     = 1433
        protocol    = "tcp"
        cidr_blocks = var.allowed_cidr_blocks
      }
    ]
  )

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

module "rds" {
  source                          = "../TerraformModules/RDS"
  count                           = length(try(var.network.subnets, [])) > 0 && lookup(var.rds, "password", null) != null ? 1 : 0
  name                            = var.rds.name
  identifier                      = var.rds.identifier
  username                        = var.rds.username
  password                        = lookup(var.rds, "password", null)
  tags                            = var.tags
  security_group_ids              = [module.db_security_group.id]
  subnets                         = var.network.subnets
  multi_az                        = var.rds.multi_az
  instance_class                  = var.rds.instance_class
  engine                          = var.rds.engine.type
  engine_version                  = var.rds.engine.version
  license_model                   = lookup(var.rds, "license_model", null)
  allocated_storage               = var.rds.storage.allocated_storage
  max_allocated_storage           = var.rds.storage.max_allocated_storage
  backup_retention_period         = var.rds.storage.backup_retention_period
  monitoring_interval             = var.rds.monitoring.monitoring_interval
  enabled_cloudwatch_logs_exports = var.rds.monitoring.enabled_cloudwatch_logs_exports
}

module "dlm_lifecycle_role" {
  source = "../TerraformModules/DLMLifecycleRole"
  name   = "dlm-lifecycle-role-broadcomdlp"
  tags   = var.tags
}

module "broadcomdlp_backup" {
  source             = "../TerraformModules/DLMPolicy"
  execution_role_arn = module.dlm_lifecycle_role.arn
  name               = "BroadcomDLPDailyBackup"
  target_tag         = "broadcomdlp_daily_backup"
  tags               = var.tags
  enable             = try(var.backup.dlm_policy.enable, true)
  createrule         = try(var.backup.dlm_policy.createrule, { interval = 24, interval_unit = "HOURS" })
  retainrule         = var.backup.dlm_policy.retainrule
}

module "lambda_stop_instances" {
  source        = "../TerraformModules/Lambda/InstanceShutOff"
  function_name = "broadcomdlp-instance-shutoff"
  instances     = [for inst in module.enforce_instances : inst.id]
  cron          = var.backup.stop_lambda.cron
  account_id    = var.account_id
  tags          = var.tags
  enable        = var.backup.stop_lambda.enable && length(module.enforce_instances) > 0
}

module "lambda_start_instances" {
  source        = "../TerraformModules/Lambda/InstanceTurnOn"
  function_name = "broadcomdlp-instance-turnon"
  instances     = [for inst in module.enforce_instances : inst.id]
  cron          = var.backup.start_lambda.cron
  account_id    = var.account_id
  tags          = var.tags
  enable        = var.backup.start_lambda.enable && length(module.enforce_instances) > 0
}
