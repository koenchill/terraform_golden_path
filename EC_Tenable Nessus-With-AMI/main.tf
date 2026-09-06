module "instances" {
  source             = "../TerraformModules/EC2_Instance"
  count              = length(var.instances)
  subnet_id          = var.instances[count.index].subnet_id
  instance_type      = var.instances[count.index].instance_type
  ami_image          = var.instances[count.index].ami_image
  team_name          = var.tags.Project
  private_ip         = lookup(var.instances[count.index], "private_ip", null)
  resource_name      = var.instances[count.index].name
  key_pair           = var.instances[count.index].key_pair
  volume_options     = lookup(var.instances[count.index], "volume_options", [])
  root_options       = lookup(var.instances[count.index], "root_options", {})
  security_group_ids = concat([module.security_group.id], var.security_group)
  tags = merge(
    { backup_status = lookup(var.instances[count.index], "backup_status", "appbackup") },
    var.tags
  )
}

module "security_group" {
  source              = "../TerraformModules/SecurityGroup"
  allowed_cidr_blocks = var.allowed_cidr_blocks
  vpc_id              = var.vpc_id
  team_name           = var.team_name
  name                = "Tenable_Nessus_SG"
  description         = "Security group for Tenable Nessus"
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

module "nessus_ami" {
  source                  = "../TerraformModules/AMI/AMI_From_Instance"
  count                   = length(module.instances) > 0 && try(var.ami.name, "") != "" ? 1 : 0
  name                    = var.ami.name
  source_instance_id      = module.instances[0].id
  snapshot_without_reboot = lookup(var.ami, "snapshot_without_reboot", true)
  tags                    = var.tags
}

module "dlm_lifecycle_role" {
  source = "../TerraformModules/DLMLifecycleRole"
  name   = "tenable-nessus-dlm-lifecycle-role"
  tags   = var.tags
}

module "tenable_backup" {
  source             = "../TerraformModules/DLMPolicy"
  execution_role_arn = module.dlm_lifecycle_role.arn
  name               = "TenableNessusBackup"
  target_tag         = "appbackup"
  tags               = var.tags
  enable             = var.dlm_policy.enable
  createrule         = var.dlm_policy.createrule
  retainrule         = var.dlm_policy.retainrule
}
