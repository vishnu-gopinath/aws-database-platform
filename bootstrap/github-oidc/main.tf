terraform {
  required_version = ">= 1.10.0, < 2.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.80"
    }
  }
}
provider "aws" {
  region = var.aws_region
}
variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "github_owner" { type = string }
variable "github_repository" { type = string }
variable "github_environment" { type = string }
variable "role_name" { type = string }
variable "state_bucket_arn" { type = string }
variable "state_key_prefix" { type = string }
variable "state_kms_key_arn" { type = string }
variable "create_oidc_provider" {
  type    = bool
  default = true
}
variable "role_mode" {
  type    = string
  default = "apply"
  validation {
    condition     = contains(["plan", "apply"], var.role_mode)
    error_message = "role_mode must be plan or apply."
  }
}
variable "tags" {
  type    = map(string)
  default = {}
}
data "aws_caller_identity" "current" {}
resource "aws_iam_openid_connect_provider" "github" {
  count           = var.create_oidc_provider ? 1 : 0
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
  tags            = var.tags
}
data "aws_iam_openid_connect_provider" "existing" {
  count = var.create_oidc_provider ? 0 : 1
  url   = "https://token.actions.githubusercontent.com"
}
locals {
  github_oidc_provider_arn = var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : data.aws_iam_openid_connect_provider.existing[0].arn
}
data "aws_iam_policy_document" "github_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.github_oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_owner}/${var.github_repository}:environment:${var.github_environment}"]
    }
  }
}
resource "aws_iam_role" "github" {
  name               = var.role_name
  assume_role_policy = data.aws_iam_policy_document.github_assume.json
  tags               = var.tags
}
data "aws_iam_policy_document" "state_access" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = [var.state_bucket_arn]
    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values   = ["${var.state_key_prefix}/*", var.state_key_prefix]
    }
  }
  statement {
    actions   = var.role_mode == "apply" ? ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"] : ["s3:GetObject"]
    resources = ["${var.state_bucket_arn}/${var.state_key_prefix}/*"]
  }
  statement {
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${var.state_bucket_arn}/${var.state_key_prefix}/*.tflock"]
  }
  statement {
    actions   = ["kms:Encrypt", "kms:Decrypt", "kms:GenerateDataKey", "kms:DescribeKey"]
    resources = [var.state_kms_key_arn]
  }
}
resource "aws_iam_role_policy" "state_access" {
  name   = "terraform-state-access"
  role   = aws_iam_role.github.id
  policy = data.aws_iam_policy_document.state_access.json
}
output "role_arn" {
  value = aws_iam_role.github.arn
}

resource "aws_iam_policy" "terraform_execution" {
  count       = var.role_mode == "apply" ? 1 : 0
  name        = "${var.role_name}-execution"
  description = "Terraform execution permissions; review and scope further for this account."
  policy      = file("${path.module}/terraform-execution-policy.json")
  tags        = var.tags
}
resource "aws_iam_role_policy_attachment" "terraform_execution" {
  count      = var.role_mode == "apply" ? 1 : 0
  role       = aws_iam_role.github.name
  policy_arn = aws_iam_policy.terraform_execution[0].arn
}

resource "aws_iam_policy" "terraform_plan" {
  count       = var.role_mode == "plan" ? 1 : 0
  name        = "${var.role_name}-plan-read"
  description = "Read-only AWS inventory access for Terraform plan and refresh."
  policy      = file("${path.module}/terraform-plan-policy.json")
  tags        = var.tags
}
resource "aws_iam_role_policy_attachment" "terraform_plan" {
  count      = var.role_mode == "plan" ? 1 : 0
  role       = aws_iam_role.github.name
  policy_arn = aws_iam_policy.terraform_plan[0].arn
}
