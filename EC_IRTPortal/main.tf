module "instances" {
    source = "../TerraformModules/EC2_Instance"
    count = length(var.instances)
    security_group_ids = [module.security_group.id]
    instance_type = lookup(var.instances[count.index], "instance_type", null)
    resource_name = lookup(var.instances[count.index], "name", null)
    subnet_id = var.networking.subnet_id[0]
    private_ip = lookup(var.instances[count.index], "private_ip", null)
    ami-image = lookup(var.instances[count.index], "ami_image", null)
    volume_options = lookup(var.instances[count.index], "volume_options", null)
    key_pair = lookup(var.instances[0], "key_pair", null)
    root_options = var.instances[0].root_options
    tags = merge(
        tomap({ backup_status = lookup(var.instances[count.index], "backup_status", null) }),
        var.tags
    )
}

module "security_group" {
  source      = "../TerraformModules/SecurityGroup"
  vpc_id      = var.networking.vpc_id
  team_name   = var.tags.Project
  name        = "IRTPortal"
  description = "Test SG for IRT Portal."
  
  
  ingress = [{
      description      = "SSH"
      from_port        = 22
      to_port          = 22
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },{
      description      = "HTTPs"
      from_port        = 443
      to_port          = 443
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },{
      description      = "Siteminder"
      from_port        = 44443
      to_port          = 44443
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },{
      description      = "RDP"
      from_port        = 3389
      to_port          = 3389
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },{
      description      = "HTTPs"
      from_port        = 8000
      to_port          = 8000
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },{
      description      = "DB"
      from_port        = 1522
      to_port          = 1522
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },{
      description      = "SMB"
      from_port        = 445
      to_port          = 445
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },{
      description      = "ICMP"
      from_port        = -1
      to_port          = -1
      protocol         = "icmp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },{
      description      = "HTTPs"
      from_port        = 8443
      to_port          = 8443
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },{
      description      = "SiteMinder"
      from_port        = 44443
      to_port          = 44443
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    },{
      description      = "DB"
      from_port        = 2484
      to_port          = 2484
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

resource "aws_network_interface" "IRT_eni" {
    count = length(var.instances[0].attached_enis)
    subnet_id = var.networking.subnet_id[0]
    private_ips = [var.instances[0].attached_enis[count.index].address]
    security_groups = [module.connection_security_group.id]

    attachment {
        instance = module.instances[0].id
        device_index = count.index + 1
    }
    tags = merge(
        tomap({ Name = lookup(var.instances[0].attached_enis[count.index], "name", null) }),
        var.tags
    )
}

module "connection_security_group" {
    source = "../TerraformModules/SecurityGroup"
    vpc_id = var.networking.vpc_id
    team_name = var.tags.Project
    name = "IRTPortal-connections"
    description = "IRTPortal Connection SG."
    ingress_ingress = [{
        description = "HTTPs"
        from_port = 443
        to_port = 443
        protocol = "tcp"
        cidr_blocks      = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
    },{
        description = "HTTPs"
        from_port = 8000
        to_port = 8000
        protocol = "tcp"
        cidr_blocks      = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
    },{
        description = "HTTPs"
        from_port = 8443
        to_port = 8443
        protocol = "tcp"
        cidr_blocks      = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
    },{
        description = "DB"
        from_port = 1522
        to_port = 1522
        protocol = "tcp"
        cidr_blocks      = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
    },{
        description = "SMB"
        from_port = 445
        to_port = 445
        protocol = "tcp"
        cidr_blocks      = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
    },{
        description = "ICMP"
        from_port = -1
        to_port = -1
        protocol = "icmp"
        cidr_blocks      = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
    },{
        description = "DB"
        from_port = 2484
        to_port = 2484
        protocol = "tcp"
        cidr_blocks      = ["0.0.0.0/0"]
        ipv6_cidr_blocks = ["::/0"]
    }
    ]
}

resource "aws_security_group" "example" {
  name        = "example-sg"
  description = "Example security group"
  vpc_id      = "vpc-123456"

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  # Additional ingress or egress rules can be added here
}



# module "lambda_stop_instances" {
#   source = "../TerrraformModules/Lambda/InstancesShutOff"
#   instances = var.envirobment == "development" ? [module.instance[0].id] : [module.instance[1].id
#   cron = var.backup.stop_instance_lambda.cron
#   account_id = var.account_id
#   tags       = var.tags
#   enable     = var.backup.stop_instance_lambda.enable
# }

# module "IRTPortal_Daily_Back_weekly" {
#   source = "../TerraformModules/DLMPolicy"
#   execution_role_arn = aws_iam_role.dlm_lifecycle_role.arn
#   name = "IRTPortal_daily_backup"
#   target_tag = "IRTPortal_daily_backup"
#   tags = var.tags
#   enable = var.backup.dlm_daily_policy.enable
#   createrule = var.backup.dlm_daily_policy.createrule
#   retainrule = var.backup.dlm_daily_policy_retainrule
#   resource_type = "VOLUME"
#  }

#  module "IRTPortal_weekly_Backup_DLM" {
#   source = "../TerraformModules/DLMPolicy"
#   execution_role_arn = aws_iam_role.dlm_lifecycle_role.arn
#   name = "IRTPortal_daily_backup"
#   target_tag = "IRTPortal_daily_backup"
#   tags = var.tags
#   enable = var.backup.dlm_daily_policy.enable
#   createrule = var.backup.dlm_weekly_policy.createrule
#   retainrule = var.backup.dlm_weekly_policy_retainrule
#  }

# module "lambda_start_instances" {
#   source = "../TerrraformModules/Lambda/InstanceTurnOn"
#   instances = var.envirobment == "development" ? [module.instance[0].id, : module.instance[1].id, : module.instance[2].id, module.instance[3.id, module.instance[4].id] ]
#   cron = var.backup.stop_instance_lambda.cron
#   account_id = var.account_id
#   tags       = var.tags
#   enable     = var.backup.stop_instance_lambda.enable
# }

# Policy document for assuming IAM aws_iam_role
data "aws_iam_policy_document" "assume_role" {
  statement {
    effect = "Allow"

    principals {
      type = "Service"
      identifiers = ["dlm.amazon.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

# IAM Role used to assume DLM Lifecycle role through policy document
data "aws_iam_policy_document" "assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "dlm_lifecycle_role" {
  name               = "dlm-lifecycle-role-IRTPortal"
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

# Polyc document for underlying actions completed during the DLM lifecycle policy
data "aws_iam_policy" "dlm_lifecycle" {
  #Allow all necessary Instance, Volume, and Snapshot related actions.
  statement {
    effect = "Allow"
    actions = ["ec2:CreateTags"]
    resources = ["arn:aws:ec2:*::snapshot"]
  }
}

# IAM role policy creation using role and policy created above
resource "aws_iam_role_policy" "dlm_lifecycle" {
  name = "dlm-lifecycle-policy-irt"
  role = aws_iam_role.dlm_lifecycle_role.id
  policy = "data.aws_iam_policy_document.dlm_lifecycle.json"
}

# AWS SSM Script
module "pre_post_scripts_document" {
  source = "../TerraformModules/SSM_document"

  name = "ABCPostScript"  # Name of the SSM document

  tags = merge(
    tomap({DLMScriptsAccess = true}),  # Tag for identifying script access
    var.tags  # Additional tags from input variables
  )

  content = <<DOC
schemaVersion: '2.2'  # Specifies the schema version for the SSM document
description: SSM Document for Amazon Data Lifecycle Manager Pre/Post script

parameters:
  executionId: 
    type: "String"  # Defines a string parameter for execution ID
    default: "None"  # Default value for executionId
    description: "(Required) Specifies the unique identifier associated with a pre and/or post execution"
    allowedPattern: "^(None|[a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12})$"  # Allowed pattern for UUID

  command: 
    type: "String"  # Defines a string parameter for the command
    default: "dry-run"  # Default value for command
    description: "(Required) Specifies whether pre-script and/or post-script should be executed."
    allowedValues:
      - "pre-script"
      - "post-script"
      - "dry-run"

mainSteps:
  - action: "aws:runPowerShellScript"  # Specifies to run a PowerShell script on the target instance
    name: "run_pre_post_scripts_irt"  # Name of the step
    description: "XYZ DB Freeze and Thaw"  # Description of the step
    inputs:
      runCommand:
        - $OPERATION = "{{command}}"  # Sets the operation variable based on the command input
          function execute_pre_script {
            cmd /C "D:\DBSupport\scripts\ABC_stop_main.bat > D:\DBSupport\scripts\logs\ABC_stop_main.bat.%date:~10,4%%date:~4,2%%date:~7,2%.%time:~0,2%%time:~3,2%%time:~6,2%.log 2>&1"
          }
          function execute_post_script {
            cmd /C "D:\DBSupport\scripts\ABC_start_main.bat > D:\DBSupport\scripts\logs\ABC_start_main.bat.%date:~10,4%%date:~4,2%%date:~7,2%.%time:~0,2%%time:~3,2%%time:~6,2%.log 2>&1"
          }
          switch -Exact ($OPERATION) {
            "pre-script"  { execute_pre_script }
            "post-script" { execute_post_script }
            "dry-run"     { echo "No further actions" }
          }
DOC
}
