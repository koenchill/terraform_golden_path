resource "aws_instance" "instance" {
  count = length(var.instance)
  ami = var.instance[count.index].ami_image
  subnet_id = var.instance[count.index].subnet_id # network interface?
  instance_type = var.instance[count.index].instance_type
  vpc_security_group_ids = concat([module.orgg_agents_and_services_security_group.id], var.security_groups_security_group
  key_name = var.instances[count.index].key_pair
  root_block_device {
    volume_size = var.instances[count.index].root_options.size
    volume_type = var.instances[count.index].root_options.
    encrypted = false
    delete_on_termination = false
    tags ={
      Name = var.instances[count.index].root_options.key_name
      Project = var.tags
      Environment = var.tags.Environment
      Owner = var.tags.Owner
      Buiness-Unit = var.tags.Buiness_Unit
    }
  }
  
  tags = merge(tomap({
    Name = var.instances[count.index].key_name
  }),
  var.tags
  )
  
  lifecycle {
    ignore_changes = [root_block_device[0].volume_size, root_block_device[0].volume_type]
  }

module "RHEL_AMI" {
  source                  = "../EC_TerraformModules/AMI/AMI_From_Instances"
  count                   = var.RHEL9_AMI == {} ? 0 : 1
  name                    = var.RHEL9_AMI.name
  source_instance_id      = var.RHEL9_AMI.source_instance_id
  snapshot_without_reboot = var.RHEL9_AMI.snapshot_without_reboot
  tags                   = var.tags
}

module "WIN_AMI" {
  source                  = "../EC_TerraformModules/AMI/AMI_From_Instances"
  count                   = var.WIN_AMI == {} ? 0 : 1
  name                    = var.WIN_AMI.name
  source_instance_id      = var.WIN_AMI.source_instance_id
  snapshot_without_reboot = var.WIN_AMI.snapshot_without_reboot
  tag                    = var.tags
}

module "ABC_agents_and_services_security_group" {
  source      = "../EC_TerraformModules/SecurityGroups"
  vpc_id      = var.network_vpc.id
  team_name   = var.tags.Project
  name        = "xyz_agents_and_service"
  description = "Ports required for ISAO agent"

  ingress = [
    {
      description = "Cribl connection"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["10.10.10.0/32"]
    },
    {
      description      = "SSH access"
      from_port        = 22
      to_port          = 22
      protocol         = "tcp"
      cidr_blocks      = ["10.10.10.0/32"]
      ipv6_cidr_blocks = []
    },
    {
      description      = "inbound"
      from_port        = 56
      to_port          = 56
      protocol         = "tcp"
      cidr_blocks      = ["10.10.10.0/32"]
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

# Part of integrating existing security groups.
# Allow SSH from security VPN to servers.
module "ABC_ssh_vpn_security_group" {
  source      = "../EC_TerraformModules/SecurityGroups"
  vpc_id      = var.network.vpc_id
  team_name   = var.tags.Project
  name        = "ABC_SSH_VPN"
  description = "Allow SSH from security VPN to servers"

  ingress = [
    {
      description = "ABC VPN"
      from_port   = 0
      to_port     = 65535
      protocol    = "tcp"
      cidr_blocks = ["10.10.10.0/32"]
    },
    {
      description = "SSH access for specific host"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["10.10.10.0/32"]
    },
    {
      description = "Temporary SSH access, delete soon"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["10.10.10.0/32"]
    },
    {
      description = "ABC VPN"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["10.10.10.0/32"]
    },
    {
      description = "ABC VPN RANGE #4"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["10.10.10.0/32"]
    },
    {
      description = "ABC VPN RANGE #5"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["10.10.10.0/32"]
    }
  ]

  egress = [
    {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["10.10.10.0/32"]
    }
  ]
}
