# Thin environment for the platform account: only inputs differ between dev, stage and prod.

terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }

  # State lives in this environment's own bucket in the platform account (created by the landing zone).
  backend "s3" {
    bucket       = "acme-prod-tfstate-333333333333"
    key          = "platform/hub/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "us-east-1"

  # The pipeline assumes a role in this environment's platform account through OIDC. No static keys.
  assume_role {
    role_arn = "arn:aws:iam::333333333333:role/TerraformPipeline"
  }

  default_tags {
    tags = {
      environment = "prod"
      managed-by  = "terraform"
      repo        = "infra-live"
    }
  }
}

module "platform" {
  source = "../../stacks/platform"

  name        = "platform"
  environment = "prod"

  # From the landing-zone platform stack output private_subnet_ids. Placeholders.
  private_subnet_ids = ["subnet-aaaa1111", "subnet-bbbb2222", "subnet-cccc3333"]

  kubernetes_version = "1.31"
  node_min           = 3
  node_max           = 10
  node_desired       = 3

  # Products request their repositories here by pull request.
  image_repositories = {
    orders = ["api", "worker"]
  }

  secret_names      = ["argocd-admin", "cluster-registration"]
  pipeline_subjects = ["repo:guhasourav1990-art/infra-live:environment:prod"]

  tags = { owner = "platform-team", cost-center = "platform-prod" }
}

output "cluster_name" {
  value = module.platform.cluster_name
}

output "repository_urls" {
  value = module.platform.repository_urls
}
