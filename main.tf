###############################################################################
# Módulo EKS – cluster público
###############################################################################

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "20.8.4"

  # Identificação
  cluster_name    = var.cluster_name
  cluster_version = "1.27"

  # Rede
  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids   # sub-nets privadas (ou públicas) do seu VPC

  # ────────────────────────────────────────────────────────────────
  # ENDPOINT DA API
  #   - Public access  : ON   (qualquer IP—depois restrinja)
  #   - Private access : OFF
  # ────────────────────────────────────────────────────────────────
  cluster_endpoint_public_access        = true
  cluster_endpoint_private_access       = false
  cluster_endpoint_public_access_cidrs  = ["0.0.0.0/0"]
  #                     ↑ troque depois pelos blocos de IP dos shared-runners
  #                       ou da sua VPN/escritório.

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
