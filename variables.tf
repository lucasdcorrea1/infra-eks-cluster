# infra-gitlab-runner/variables.tf
variable "region" {
  type    = string
  default = "sa-east-1"
}

variable "cluster_name" {
  type    = string
  default = "whodo-cluster"
}

variable "vpc_id" {
  description = "VPC ID where the runner will be deployed"
  type        = string
}

variable "subnet_ids" {
  description = "List of Subnet IDs for the runner"
  type        = list(string)
}

variable "runner_registration_token" {
  description = "GitLab Runner registration token"
  type        = string
}
