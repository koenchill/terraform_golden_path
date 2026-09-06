variable "name" {
  description = "Name tag for the volume"
  type        = string
}

variable "availability_zone" {
  type = string
}

variable "size" {
  description = "Size in GiB"
  type        = number
}

variable "type" {
  type    = string
  default = "gp3"
}

variable "encrypted" {
  type    = bool
  default = true
}

variable "kms_key_id" {
  type    = string
  default = null
}

variable "iops" {
  type    = number
  default = null
}

variable "throughput" {
  type    = number
  default = null
}

variable "snapshot_id" {
  type    = string
  default = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
