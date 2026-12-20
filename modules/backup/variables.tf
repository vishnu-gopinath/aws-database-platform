variable "name" { type = string }
variable "kms_key_arn" { type = string }
variable "selection_tags" {
  type = map(string)
}
variable "schedule" {
  type    = string
  default = "cron(0 5 ? * * *)"
}
variable "delete_after_days" {
  type    = number
  default = 120
}
variable "move_to_cold_storage_after_days" {
  type    = number
  default = 30
}
variable "enable_vault_lock" {
  type    = bool
  default = false
}
variable "vault_lock_changeable_days" {
  type    = number
  default = 3
}
variable "tags" {
  type    = map(string)
  default = {}
}

variable "destination_vault_arn" {
  description = "Optional destination backup vault ARN for cross-Region or cross-account copy."
  type        = string
  default     = null
}
variable "copy_retention_days" {
  type    = number
  default = 365
}
