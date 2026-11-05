mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }

  mock_resource "aws_sqs_queue" {
    defaults = {
      arn = "arn:aws:sqs:eu-west-1:123456789012:mock-queue"
    }
  }
}

variables {
  name               = "orders"
  environment        = "dev"
  name_suffix        = "a1b2"
  vpc_id             = "vpc-0123456789abcdef0"
  private_subnet_ids = ["subnet-aaaa1111", "subnet-bbbb2222"]
  image_names        = ["api", "worker"]
}

run "dev_names_follow_the_convention" {
  command = plan

  assert {
    condition     = module.storage.bucket_name == "orders-dev-a1b2"
    error_message = "Bucket name must be <product>-<environment>-<suffix>."
  }
}

run "prod_names_follow_the_convention" {
  command = plan

  variables {
    environment = "prod"
  }

  assert {
    condition     = module.storage.bucket_name == "orders-prod-a1b2"
    error_message = "Bucket name must be <product>-<environment>-<suffix>."
  }
}

run "every_image_gets_a_repository" {
  command = plan

  assert {
    condition     = length(module.registry.repository_urls) == 2
    error_message = "Expected one repository per image."
  }
}

run "rejects_invalid_environment" {
  command = plan

  variables {
    environment = "sandbox"
  }

  expect_failures = [var.environment]
}
