###############################################################################
# Módulo EKS – cluster público (usa CMK já existente)
###############################################################################

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "20.8.4"

  # Identificação
  cluster_name    = var.cluster_name
  cluster_version = "1.27"

  # Rede
  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids

  # Endpoint da API (público)
  cluster_endpoint_public_access       = true
  cluster_endpoint_private_access      = false
  cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"]

  # Evita recriar recursos que já existem
  create_cloudwatch_log_group = false
  create_kms_key              = false

  # ── usa a CMK/alias já criada manualmente ─────────────────────
  cluster_encryption_config = {
    provider_key_arn = "arn:aws:kms:sa-east-1:034873185528:alias/eks/whodo-cluster"
    resources        = ["secrets"]
  }
  # ──────────────────────────────────────────────────────────────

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
