variable "region" {
  description = "Região AWS"
  type        = string
  default     = "sa-east-1"
}

variable "cluster_name" {
  description = "Nome do cluster EKS"
  type        = string
  default     = "whodo-cluster"
}

variable "subnet_ids" {
  description = "Subnets privadas onde ficarão EKS e runner"
  type        = list(string)
}

variable "vpc_id" {
  description = "ID da VPC"
  type        = string
}

variable "runner_registration_token" {
  description = "Token do GitLab para registrar o runner"
  type        = string
}
