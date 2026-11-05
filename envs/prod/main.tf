terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }

  backend "s3" {}
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      environment = "prod"
      managed-by  = "terraform"
    }
  }
}

# Production differs from lower environments only by inputs: three zones, a larger node pool,
# and a pipeline identity that can be assumed only from the protected prod environment.
module "platform" {
  source = "../../stacks/platform"

  name               = "demo"
  environment        = "prod"
  cidr               = "10.30.0.0/16"
  zone_count         = 3
  kubernetes_version = "1.31"
  node_min           = 3
  node_max           = 9
  node_desired       = 3
  secret_names       = ["db-password", "api-token"]
  pipeline_subjects  = ["repo:example-org/infra-live:environment:prod"]
  tags               = { team = "platform", cost-center = "platform-prod" }
}

output "cluster_name" {
  value = module.platform.cluster_name
}
