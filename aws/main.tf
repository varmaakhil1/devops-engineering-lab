terraform {
  required_version = ">= 1.10, < 2.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.100.0"
    }
  }
}
provider "aws" {
  region = "eu-central-1"
  default_tags {
    tags = { Environment = var.environment }
  }
}
variable "environment" {
  type    = string
  default = "lab"
  validation {
    condition     = contains(["lab", "test"], var.environment)
    error_message = "Use lab or test."
  }
}
variable "client" {
  type    = string
  default = null
}
module "network" {
  source = "./modules/network"
  cidr   = var.environment == "lab" ? "10.70.0.0/16" : "10.71.0.0/16"
  client = var.client
}
output "web_group" {
  value = module.network.web_group
}
data "aws_iam_policy_document" "read_assets" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::example-${var.environment}-assets/public/*"]
  }
}
output "policy_example" {
  value = data.aws_iam_policy_document.read_assets.json
}
