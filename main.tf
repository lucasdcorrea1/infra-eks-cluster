provider "aws" {
  region = var.region
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "20.8.4"

  cluster_name    = var.cluster_name
  cluster_version = "1.27"
  vpc_id          = var.vpc_id
  subnet_ids      = var.subnet_ids

  # ─────────────────────────────────────────────────────────────
  # Endpoint público ─ os runners (ou qualquer host) acessam via Internet
  # Se quiser restringir, troque "0.0.0.0/0" pela faixa de IP que você deseja.
  # ─────────────────────────────────────────────────────────────
  cluster_endpoint_public_access           = true
  cluster_endpoint_private_access          = false   # deixa só o público
  cluster_endpoint_public_access_cidrs     = ["0.0.0.0/0"]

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
