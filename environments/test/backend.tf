terraform {
  backend "s3" {
    key          = "aws-database-platform/test/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
