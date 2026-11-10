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
    bucket       = "acme-stage-tfstate-222222222222"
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
    role_arn = "arn:aws:iam::222222222222:role/TerraformPipeline"
  }

  default_tags {
    tags = {
      environment = "stage"
      managed-by  = "terraform"
      repo        = "infra-live"
    }
  }
}

module "platform" {
  source = "../../stacks/platform"

  name        = "platform"
  environment = "stage"

  # From the landing-zone platform stack output private_subnet_ids. Placeholders.
  private_subnet_ids = ["subnet-aaaa1111", "subnet-bbbb2222", "subnet-cccc3333"]

  kubernetes_version = "1.31"
  node_min           = 2
  node_max           = 4
  node_desired       = 2

  # Products request their repositories here by pull request.
  image_repositories = {
    orders = ["api", "worker"]
  }

  secret_names      = ["argocd-admin", "cluster-registration"]
  pipeline_subjects = ["repo:guhasourav1990-art/infra-live:environment:stage"]

  tags = { owner = "platform-team", cost-center = "platform-stage" }
}

output "cluster_name" {
  value = module.platform.cluster_name
}

output "repository_urls" {
  value = module.platform.repository_urls
}
