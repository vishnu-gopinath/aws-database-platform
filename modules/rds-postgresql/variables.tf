variable "identifier" { type = string }
variable "engine_version" { type = string }
variable "instance_class" { type = string }
variable "allocated_storage" {
  type    = number
  default = 100
}
variable "max_allocated_storage" {
  type    = number
  default = 1000
}
variable "db_name" { type = string }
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
variable "monitoring_interval" {
  type    = number
  default = 60
}
variable "tags" {
  type    = map(string)
  default = {}
}
