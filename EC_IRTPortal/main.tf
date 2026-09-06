module "instances" {
  source             = "../TerraformModules/EC2_Instance"
  count              = length(var.instances)
  security_group_ids = [module.security_group.id]
  instance_type      = lookup(var.instances[count.index], "instance_type", null)
  resource_name      = lookup(var.instances[count.index], "name", null)
  subnet_id          = var.networking.subnet_id[0]
  private_ip         = lookup(var.instances[count.index], "private_ip", null)
  ami_image          = lookup(var.instances[count.index], "ami_image", null)
  volume_options     = lookup(var.instances[count.index], "volume_options", [])
  key_pair           = lookup(var.instances[count.index], "key_pair", null)
  root_options       = lookup(var.instances[count.index], "root_options", {})
  team_name          = var.tags.Project
  tags = merge(
    { backup_status = lookup(var.instances[count.index], "backup_status", "IRTPortal_daily_backup") },
    var.tags
  )
}

module "security_group" {
  source              = "../TerraformModules/SecurityGroup"
  allowed_cidr_blocks = var.allowed_cidr_blocks
  vpc_id              = var.networking.vpc_id
  team_name           = var.tags.Project
  name                = "IRTPortal"
  description         = "Security group for IRT Portal"
  tags                = var.tags

  ingress_rules = [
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
      description = "SiteMinder"
      from_port   = 44443
      to_port     = 44443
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
      description = "Application"
      from_port   = 8000
      to_port     = 8000
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "Oracle"
      from_port   = 1522
      to_port     = 1522
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidr_blocks
    },
    {
      description = "SMB"
      from_port   = 445
      to_port     = 445
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidr_blocks
    },
    {
      description = "ICMP"
      from_port   = -1
      to_port     = -1
      protocol    = "icmp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "Alt HTTPS"
      from_port   = 8443
      to_port     = 8443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "Oracle TCPS"
      from_port   = 2484
      to_port     = 2484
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

module "connection_security_group" {
  source              = "../TerraformModules/SecurityGroup"
  allowed_cidr_blocks = var.allowed_cidr_blocks
  vpc_id              = var.networking.vpc_id
  team_name           = var.tags.Project
  name                = "IRTPortal-connections"
  description         = "IRT Portal connection security group"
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
      description = "Application"
      from_port   = 8000
      to_port     = 8000
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "Alt HTTPS"
      from_port   = 8443
      to_port     = 8443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "Oracle"
      from_port   = 1522
      to_port     = 1522
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidr_blocks
    },
    {
      description = "SMB"
      from_port   = 445
      to_port     = 445
      protocol    = "tcp"
      cidr_blocks = var.allowed_cidr_blocks
    },
    {
      description = "ICMP"
      from_port   = -1
      to_port     = -1
      protocol    = "icmp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "Oracle TCPS"
      from_port   = 2484
      to_port     = 2484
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

resource "aws_network_interface" "irt_eni" {
  count           = length(var.instances) > 0 ? length(lookup(var.instances[0], "attached_enis", [])) : 0
  subnet_id       = var.networking.subnet_id[0]
  private_ips     = [var.instances[0].attached_enis[count.index].address]
  security_groups = [module.connection_security_group.id]

  attachment {
    instance     = module.instances[0].id
    device_index = count.index + 1
  }

  tags = merge(
    { Name = lookup(var.instances[0].attached_enis[count.index], "name", "irt-eni-${count.index}") },
    var.tags
  )
}

module "dlm_lifecycle_role" {
  source = "../TerraformModules/DLMLifecycleRole"
  name   = "dlm-lifecycle-role-irtportal"
  tags   = var.tags
}

module "irtportal_daily_backup" {
  source             = "../TerraformModules/DLMPolicy"
  execution_role_arn = module.dlm_lifecycle_role.arn
  name               = "IRTPortalDailyBackup"
  target_tag         = "IRTPortal_daily_backup"
  tags               = var.tags
  enable             = var.backup.dlm_daily_policy.enable
  createrule         = var.backup.dlm_daily_policy.createrule
  retainrule         = var.backup.dlm_daily_policy.retainrule
  resource_type      = "VOLUME"
}

module "irtportal_weekly_backup" {
  source             = "../TerraformModules/DLMPolicy"
  execution_role_arn = module.dlm_lifecycle_role.arn
  name               = "IRTPortalWeeklyBackup"
  target_tag         = "IRTPortal_daily_backup"
  tags               = var.tags
  enable             = var.backup.dlm_weekly_policy.enable
  createrule         = var.backup.dlm_weekly_policy.createrule
  retainrule         = var.backup.dlm_weekly_policy.retainrule
}

module "lambda_stop_instances" {
  source        = "../TerraformModules/Lambda/InstanceShutOff"
  function_name = "irtportal-instance-shutoff"
  instances     = [for inst in module.instances : inst.id]
  cron          = var.backup.stop_instance_lambda.cron
  account_id    = var.account_id
  tags          = var.tags
  enable        = var.backup.stop_instance_lambda.enable && length(module.instances) > 0
}

module "lambda_start_instances" {
  source        = "../TerraformModules/Lambda/InstanceTurnOn"
  function_name = "irtportal-instance-turnon"
  instances     = [for inst in module.instances : inst.id]
  cron          = var.backup.start_instance_lambda.cron
  account_id    = var.account_id
  tags          = var.tags
  enable        = var.backup.start_instance_lambda.enable && length(module.instances) > 0
}

module "pre_post_scripts_document" {
  source = "../TerraformModules/SSM_Document"
  name   = "IRTPortalPostScript"
  tags = merge(
    { DLMScriptsAccess = "true" },
    var.tags
  )

  content = <<-DOC
    schemaVersion: "2.2"
    description: SSM Document for Amazon Data Lifecycle Manager pre/post script
    parameters:
      executionId:
        type: String
        default: None
        description: Unique identifier associated with a pre and/or post execution
        allowedPattern: "^(None|[a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12})$"
      command:
        type: String
        default: dry-run
        description: Whether pre-script and/or post-script should be executed
        allowedValues:
          - pre-script
          - post-script
          - dry-run
    mainSteps:
      - action: aws:runPowerShellScript
        name: run_pre_post_scripts_irt
        description: IRT database freeze and thaw
        inputs:
          runCommand:
            - |
              $OPERATION = "{{command}}"
              function execute_pre_script {
                cmd /C "D:\DBSupport\scripts\ABC_stop_main.bat > D:\DBSupport\scripts\logs\ABC_stop_main.log 2>&1"
              }
              function execute_post_script {
                cmd /C "D:\DBSupport\scripts\ABC_start_main.bat > D:\DBSupport\scripts\logs\ABC_start_main.log 2>&1"
              }
              switch -Exact ($OPERATION) {
                "pre-script"  { execute_pre_script }
                "post-script" { execute_post_script }
                "dry-run"     { echo "No further actions" }
              }
  DOC
}
