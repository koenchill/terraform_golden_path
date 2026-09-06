variable "volume_id" {
  type = string
}

variable "instance_id" {
  type = string
}

variable "device_name" {
  type    = string
  default = "/dev/sdf"
}

variable "force_detach" {
  type    = bool
  default = false
}

variable "skip_destroy" {
  type    = bool
  default = false
}
