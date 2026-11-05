mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["zone-a", "zone-b", "zone-c"]
    }
  }

  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
    }
  }

  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }

  mock_resource "aws_iam_openid_connect_provider" {
    defaults = {
      arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
    }
  }
}

variables {
  name               = "demo"
  environment        = "dev"
  cidr               = "10.30.0.0/16"
  kubernetes_version = "1.31"
  secret_names       = ["db-password"]
  pipeline_subjects  = ["repo:example-org/infra-live:environment:dev"]
  tags               = { team = "platform", cost-center = "demo" }
}

run "stack_plans_with_all_four_building_blocks" {
  command = plan

  assert {
    condition     = length(module.network.private_subnet_ids) == 2
    error_message = "Network should expose two private subnets for two zones."
  }

  assert {
    condition     = length(module.secrets.secret_ids) == 1
    error_message = "One secret container expected."
  }
}

run "three_zone_environment_scales_the_network" {
  command = plan

  variables {
    zone_count = 3
  }

  assert {
    condition     = length(module.network.private_subnet_ids) == 3
    error_message = "Three zones should give three private subnets."
  }
}
