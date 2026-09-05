###############################################################################################################
#
# DbProtect Infra Code
#
###############################################################################################################

# Application Resources - Console Server

# Module to create Console instance within the environment pulled from the respective tfvars file.

module "console_instances" {
  source                  = "../TerraformModules/EC2_Instance"
  count                   = length(var.console_instances)
  subnet_id               = var.console_instances[count.index].subnet_id
  instance_type           = var.console_instances[count.index].instance_type
  ami-image               = var.console_instances[count.index].ami_image
  team_name               = var.tags.Project
  private_ip              = lookup(var.console_instances[count.index], "private_ip", null)
  resource_name           = var.console_instances[count.index].name
  key_pair                = var.console_instances[count.index].key_pair
  volume_options          = lookup(var.console_instances[count.index], "volume_options", [])
  root_options            = lookup(var.console_instances[count.index], "root_options", {})
  security_group_ids      = concat([module.console_security_group.id], var.security_group)
  tags                    = merge(
    tomap({ backup_status = lookup(var.console_instances[count.index], "backup_status", null) }), var.tags
  )
}

# Module to create security group for Enforce instance. Allows connections from the on-prem scan engine servers abd the databse server.
module "console_security_group" {
  source      = "../TerraformModules/SecurityGroup"
  vpc_id      = var.vpc_id
  team_name   = var.tags.Project
  name        = "DbProtect-consoleSecurityGroup"
  description = "Security group for DbProtect Console Server"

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
