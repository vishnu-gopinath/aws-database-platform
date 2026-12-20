variable "cluster_identifier" { type = string }
variable "engine_version" { type = string }
variable "database_name" { type = string }
variable "master_username" { type = string }
variable "instance_class" { type = string }
variable "instance_count" {
  type    = number
  default = 2
}
variable "subnet_group_name" { type = string }
variable "security_group_ids" { type = list(string) }
variable "kms_key_arn" { type = string }
variable "backup_retention_period" {
  type    = number
  default = 35
}
variable "deletion_protection" {
  type    = bool
  default = true
}
variable "cluster_parameter_group_name" {
  type    = string
  default = null
}
variable "instance_parameter_group_name" {
  type    = string
  default = null
}
variable "tags" {
  type    = map(string)
  default = {}
}
