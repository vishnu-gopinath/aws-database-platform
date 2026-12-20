terraform {
  backend "s3" {
    key          = "aws-database-platform/prod/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
