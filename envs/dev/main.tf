terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 7.0"
    }
  }

  # Remote state: values are supplied at init time, never committed.
  #   terraform init -backend-config="bucket=<state-bucket>" -backend-config="key=dev/platform.tfstate" ...
  backend "s3" {}
}

provider "aws" {
  region = "us-east-1"

  default_tags {
    tags = {
      environment = "dev"
      managed-by  = "terraform"
    }
  }
}

module "platform" {
  source = "../../stacks/platform"

  name               = "demo"
  environment        = "dev"
  cidr               = "10.10.0.0/16"
  zone_count         = 2
  kubernetes_version = "1.31"
  node_min           = 1
  node_max           = 3
  node_desired       = 2
  secret_names       = ["db-password", "api-token"]
  pipeline_subjects  = ["repo:example-org/infra-live:environment:dev"]
  tags               = { team = "platform", cost-center = "platform-dev" }
}

output "cluster_name" {
  value = module.platform.cluster_name
}
