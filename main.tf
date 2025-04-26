###############################################################################
# Módulo EKS – cluster público (sem recriar KMS e Log Group)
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

  # ── ENDPOINT DA API ────────────────────────────────────────────
  cluster_endpoint_public_access       = true
  cluster_endpoint_private_access      = false
  cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"]
  # (troque depois pelos blocos de IP dos shared-runners ou VPN)

  # ── DESATIVA RECURSOS QUE JÁ EXISTEM ──────────────────────────
  create_cloudwatch_log_group = false        # Log Group já existe
  create_kms_key              = false        # CMK/alias já existe

  # Se o cluster usa criptografia de segredos, aponte para a CMK atual
  cluster_encryption_config_kms_key_id = "arn:aws:kms:sa-east-1:034873185528:alias/eks/whodo-cluster"

  # Node group gerenciado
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
