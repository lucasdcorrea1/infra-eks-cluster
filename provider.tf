###############################################################################
# provider.tf  –  configura o provider AWS
###############################################################################

terraform {
  required_version = ">= 1.3"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region          # usa a mesma variável já definida
}
