variable "name" {
  type = string
}

variable "source_instance_id" {
  type = string
}

variable "snapshot_without_reboot" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
