variable "bucket_name" {
  type = string
}

variable "version_status" {
  type    = string
  default = "Enabled"
}

variable "tags" {
  type    = map(string)
  default = {}
}
