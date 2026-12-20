variable "identifier" { type = string }
variable "engine_version" { type = string }
variable "engine" {
  type    = string
  default = "sqlserver-se"
  validation {
    condition     = contains(["sqlserver-se", "sqlserver-ee", "sqlserver-ex", "sqlserver-web"], var.engine)
    error_message = "Select a supported RDS SQL Server engine edition."
  }
}
variable "instance_class" { type = string }
variable "license_model" {
  type = string
  validation {
    condition     = contains(["license-included", "bring-your-own-license"], var.license_model)
    error_message = "Use license-included or bring-your-own-license after confirming eligibility."
  }
}
variable "allocated_storage" {
  type    = number
  default = 200
}
variable "max_allocated_storage" {
  type    = number
  default = 2000
}
variable "username" { type = string }
variable "subnet_group_name" { type = string }
variable "security_group_ids" { type = list(string) }
variable "kms_key_arn" { type = string }
variable "backup_retention_period" {
  type    = number
  default = 35
}
variable "multi_az" {
  type    = bool
  default = true
}
variable "deletion_protection" {
  type    = bool
  default = true
}
variable "parameter_group_name" {
  type    = string
  default = null
}
variable "option_group_name" {
  type    = string
  default = null
}
variable "tags" {
  type    = map(string)
  default = {}
}
