variable "ami_image" {
  description = "AMI ID for the instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "subnet_id" {
  description = "Subnet to launch the instance in"
  type        = string
}

variable "resource_name" {
  description = "Name tag for the instance"
  type        = string
}

variable "team_name" {
  description = "Team or project name"
  type        = string
  default     = ""
}

variable "private_ip" {
  description = "Optional static private IP"
  type        = string
  default     = null
}

variable "key_pair" {
  description = "EC2 key pair name"
  type        = string
  default     = null
}

variable "security_group_ids" {
  description = "Security groups attached to the instance"
  type        = list(string)
  default     = []
}

variable "instance_profile" {
  description = "Optional IAM instance profile name"
  type        = string
  default     = null
}

variable "root_options" {
  description = "Root volume settings (size, type, encrypted, delete_on_termination)"
  type        = any
  default     = {}
}

variable "volume_options" {
  description = "Additional EBS volumes. Each item should include device_name and optional size, type, encrypted, delete_on_termination."
  type        = any
  default     = []
}

variable "tags" {
  description = "Tags applied to the instance"
  type        = map(string)
  default     = {}
}
