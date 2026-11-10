mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = { names = ["zone-a", "zone-b", "zone-c"] }
  }

  mock_data "aws_caller_identity" {
    defaults = { account_id = "123456789012" }
  }

  mock_data "aws_iam_policy_document" {
    defaults = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
  }

  mock_resource "aws_iam_openid_connect_provider" {
    defaults = { arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com" }
  }
}

variables {
  name               = "platform"
  environment        = "dev"
  private_subnet_ids = ["subnet-aaaa1111", "subnet-bbbb2222", "subnet-cccc3333"]
  kubernetes_version = "1.31"
  image_repositories = {
    orders  = ["api", "worker"]
    billing = ["api"]
  }
  secret_names      = ["db-password"]
  pipeline_subjects = ["repo:example-org/infra-live:environment:dev"]
  tags              = { owner = "platform-team", cost-center = "platform-dev" }
}

run "each_product_gets_its_repositories" {
  command = plan

  assert {
    condition     = length(module.registry) == 2
    error_message = "One registry module call per product."
  }

  assert {
    condition     = length(module.registry["orders"].repository_urls) == 2
    error_message = "orders asked for two services."
  }
}

run "one_secret_container_is_created" {
  command = plan

  assert {
    condition     = length(module.secrets.secret_ids) == 1
    error_message = "One secret container expected."
  }
}

run "no_products_means_no_repositories" {
  command = plan

  variables {
    image_repositories = {}
  }

  assert {
    condition     = length(module.registry) == 0
    error_message = "With no products there is nothing to create."
  }
}

run "rejects_invalid_environment" {
  command = plan

  variables {
    environment = "sandbox"
  }

  expect_failures = [var.environment]
}
