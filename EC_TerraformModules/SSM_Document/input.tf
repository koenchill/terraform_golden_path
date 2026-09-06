variable "name" {
  description = "SSM document name"
  type        = string
}

variable "content" {
  description = "Document body"
  type        = string
}

variable "document_type" {
  type    = string
  default = "Command"
}

variable "document_format" {
  type    = string
  default = "YAML"
}

variable "tags" {
  type    = map(string)
  default = {}
}
