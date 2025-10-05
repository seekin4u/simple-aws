terraform {
  backend "s3" {
    bucket         = "maxsauce-infra"
    key            = "envs/test/terraform.tfstate" # path within the bucket
    region         = "us-east-1"
    use_lockfile   = true
  }
}