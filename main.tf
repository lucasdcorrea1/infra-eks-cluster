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

# 🔐 Role para EC2 acessar EKS/ECR
resource "aws_iam_role" "runner_role" {
  name = "gitlab-runner-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = { Service = "ec2.amazonaws.com" },
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "runner_policies" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  ])

  role       = aws_iam_role.runner_role.name
  policy_arn = each.value
}

resource "aws_iam_instance_profile" "runner_profile" {
  name = "gitlab-runner-instance-profile"
  role = aws_iam_role.runner_role.name
}

# 📦 Security Group para liberar saída
resource "aws_security_group" "runner_sg" {
  name   = "gitlab-runner-sg"
  vpc_id = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 🚀 EC2 GitLab Runner (com script auto-registro via user_data)
resource "aws_instance" "gitlab_runner" {
  ami                    = "ami-07b4f3c02c18576f1" # Ubuntu 22.04 LTS (sa-east-1)
  instance_type          = "t3.micro"
  subnet_id              = element(var.subnet_ids, 0)
  vpc_security_group_ids = [aws_security_group.runner_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.runner_profile.name

  user_data = base64encode(templatefile("${path.module}/scripts/install-runner.sh", {
    registration_token = var.runner_registration_token
  }))

  tags = {
    Name = "GitLab Runner EC2"
  }
}
