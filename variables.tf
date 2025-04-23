variable "region" {
  type    = string
  default = "sa-east-1"
}

variable "cluster_name" {
  type    = string
  default = "whodo-cluster"
}

variable "subnet_ids" {
  type = list(string)
}

variable "vpc_id" {
  type = string
}

variable "runner_registration_token" {
  type        = string
  description = "GitLab registration token for the runner"
}

