module "rhel_ami" {
  source                  = "../TerraformModules/AMI/AMI_From_Instance"
  count                   = try(var.rhel9_ami.source_instance_id, "") != "" ? 1 : 0
  name                    = var.rhel9_ami.name
  source_instance_id      = var.rhel9_ami.source_instance_id
  snapshot_without_reboot = lookup(var.rhel9_ami, "snapshot_without_reboot", true)
  tags                    = var.tags
}

module "win_ami" {
  source                  = "../TerraformModules/AMI/AMI_From_Instance"
  count                   = try(var.win_ami.source_instance_id, "") != "" ? 1 : 0
  name                    = var.win_ami.name
  source_instance_id      = var.win_ami.source_instance_id
  snapshot_without_reboot = lookup(var.win_ami, "snapshot_without_reboot", true)
  tags                    = var.tags
}

module "agents_and_services_security_group" {
  source              = "../TerraformModules/SecurityGroup"
  allowed_cidr_blocks = var.allowed_ssh_cidrs
  vpc_id              = var.network.vpc_id
  team_name           = var.tags.Project
  name                = "shared_agents_and_services"
  description         = "Ports required for shared agents and services"
  tags                = var.tags

  ingress_rules = length(var.allowed_ssh_cidrs) > 0 ? [
    {
      description = "SSH"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = var.allowed_ssh_cidrs
    }
  ] : []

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

module "ssh_vpn_security_group" {
  source              = "../TerraformModules/SecurityGroup"
  allowed_cidr_blocks = var.allowed_ssh_cidrs
  vpc_id              = var.network.vpc_id
  team_name           = var.tags.Project
  name                = "shared_ssh_vpn"
  description         = "Allow SSH from approved VPN ranges"
  tags                = var.tags

  ingress_rules = length(var.allowed_ssh_cidrs) > 0 ? [
    {
      description = "SSH from VPN"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = var.allowed_ssh_cidrs
    }
  ] : []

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
