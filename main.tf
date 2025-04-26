module "eks" {
  # … (os mesmos parâmetros)

  # Endpoint público
  cluster_endpoint_public_access       = true
  cluster_endpoint_private_access      = false
  cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"]

  # Não recriar Log Group nem CMK
  create_cloudwatch_log_group = false
  create_kms_key              = false

  # Usa a CMK existente para criptografar Secrets
  cluster_encryption_config = {
    resources       = ["secrets"]
    provider_key_arn = "arn:aws:kms:sa-east-1:034873185528:alias/eks/whodo-cluster"
  }

  # Node group
  eks_managed_node_groups = {
    default = {
      desired_size   = 2
      max_size       = 3
      min_size       = 1
      instance_types = ["t3.medium"]
      capacity_type  = "ON_DEMAND"
    }
  }
}
