variable "name" {
  description = "AMI name"
  type        = string
}

variable "source_instance_id" {
  description = "Instance to image"
  type        = string
}

variable "snapshot_without_reboot" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
