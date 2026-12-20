variable "name" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "ingress_rules" {
  description = "Ingress rules. Each rule must use explicit source security groups or CIDRs."
  type = map(object({
    description              = string
    from_port                = number
    to_port                  = number
    protocol                 = string
    source_security_group_id = optional(string)
    cidr_blocks              = optional(list(string), [])
  }))
  default = {}
}
variable "tags" {
  type    = map(string)
  default = {}
}
