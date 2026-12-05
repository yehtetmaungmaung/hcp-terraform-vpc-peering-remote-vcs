terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider for hub vpc
provider "aws" {
  region = "us-east-1"
}


# provider for spoke vpc 1
provider "aws" {
  alias  = "spoke-1"
  region = "ap-southeast-1"

  # Accepter's credentials.
}