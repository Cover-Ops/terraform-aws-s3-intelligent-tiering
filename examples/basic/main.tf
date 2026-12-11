# Acme's uploads bucket: objects over 128 KB go to Intelligent-Tiering; backups/ may archive after 180 days.
locals {
  project     = "acme"
  environment = "production"
  owner       = "platform@acme.example"
}

provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = local.project
      Environment = local.environment
      Owner       = local.owner
      CostCentre  = "engineering"
      ManagedBy   = "terraform"
    }
  }
}

module "s3_tiering" {
  source = "../.."
  # After publishing: source = "github.com/Cover-Ops/terraform-aws-s3-intelligent-tiering?ref=v0.1.0"

  project                 = local.project
  environment             = local.environment
  owner                   = local.owner
  bucket_names            = ["acme-uploads"]
  replace_lifecycle_rules = false # true once you have checked the bucket has no rules of its own
  archive_access_days     = 180
  archive_prefix          = "backups/"
}
