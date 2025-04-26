module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "20.8.4"

  # Identificação do cluster existente
  cluster_name    = var.cluster_name
  cluster_version = "1.27"

  # Rede do cluster existente
  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids

  # ── Somente habilita o endpoint público ───────────────────────────────
  cluster_endpoint_public_access       = true
  cluster_endpoint_private_access      = false
  cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"]
  # ──────────────────────────────────────────────────────────────────────

  # Não mexe em nada mais
  eks_managed_node_groups = {}
}
