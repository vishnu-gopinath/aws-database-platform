variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "vpc_cidr" {
  type    = string
  default = "10.50.0.0/16"
}
variable "availability_zones" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}
variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.50.10.0/24", "10.50.20.0/24"]
}

variable "database_catalog" {
  description = "Independent application database services keyed by stable application identifier."
  type = map(object({
    engine                          = string
    engine_version                  = string
    instance_class                  = string
    db_name                         = optional(string)
    username                        = string
    application_security_group_ids  = optional(list(string), [])
    application_ingress_cidrs       = optional(list(string), [])
    backup_retention_period         = optional(number, 35)
    multi_az                        = optional(bool, true)
    instance_count                  = optional(number, 2)
    allocated_storage               = optional(number, 200)
    max_allocated_storage           = optional(number, 2000)
    license_model                   = optional(string, "license-included")
    sqlserver_engine                = optional(string, "sqlserver-se")
    deletion_protection             = optional(bool, true)
    postgres_parameter_group_family = optional(string, "postgres16")
    postgres_parameters = optional(map(object({
      value        = string
      apply_method = optional(string, "immediate")
    })), {})
    sqlserver_parameter_group_family = optional(string, "sqlserver-se-16.0")
    sqlserver_parameters = optional(map(object({
      value        = string
      apply_method = optional(string, "immediate")
    })), {})
    sqlserver_option_group_major_version = optional(string, "16.00")
    sqlserver_options = optional(list(object({
      option_name = string
      port        = optional(number)
      version     = optional(string)
      settings    = optional(map(string), {})
    })), [])
    aurora_cluster_parameter_group_family  = optional(string, "aurora-postgresql16")
    aurora_instance_parameter_group_family = optional(string, "aurora-postgresql16")
    aurora_instance_parameters = optional(map(object({
      value        = string
      apply_method = optional(string, "immediate")
    })), {})
    aurora_cluster_parameters = optional(map(object({
      value        = string
      apply_method = optional(string, "immediate")
    })), {})
  }))
  default = {}
}
