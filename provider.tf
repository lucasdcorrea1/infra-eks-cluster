provider "aws" {
  region = var.region

  # opcional
  default_tags {
    tags = {
      Project = "whodo"
      Managed = "terraform"
    }
  }
}
