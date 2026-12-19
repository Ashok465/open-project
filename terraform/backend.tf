terraform {
  backend "s3" {
    bucket       = "my-terraform-state-bucket-open-project"
    key          = "open-project/terraform.tfstate"
    region       = "ap-south-2"
    use_lockfile = true
    encrypt      = true
  }
} 