variable "name" { type = string }
variable "db_instance_identifiers" {
  type    = set(string)
  default = []
}
variable "aurora_cluster_identifiers" {
  type    = set(string)
  default = []
}
variable "sns_topic_arn" { type = string }
variable "cpu_threshold" {
  type    = number
  default = 80
}
variable "free_storage_threshold_bytes" {
  type    = number
  default = 10737418240
}
variable "connection_threshold" {
  type    = number
  default = 500
}
variable "tags" {
  type    = map(string)
  default = {}
}
