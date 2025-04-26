###############################################################################
# Security Group
###############################################################################

resource "aws_security_group" "runner_sg" {
  name_prefix = "gitlab-runner-sg-${terraform.workspace}-"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS (GitLab / EKS)"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

###############################################################################
# IAM – role, policy mínima, instance profile
###############################################################################

resource "aws_iam_role" "runner_role" {
  name = "gitlab-runner-role-${terraform.workspace}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Principal = { Service = "ec2.amazonaws.com" },
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "runner_policy" {
  role = aws_iam_role.runner_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchGetImage",
          "ecr:GetDownloadUrlForLayer"
        ],
        Resource = "*"
      },
      {
        Effect   = "Allow",
        Action   = ["eks:DescribeCluster"],
        Resource = "*"
      },
      {
        Effect   = "Allow",
        Action   = ["s3:*"],
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "runner_profile" {
  name = "gitlab-runner-profile-${terraform.workspace}"
  role = aws_iam_role.runner_role.name
}

###############################################################################
# Endpoint Interface para API do EKS (privado)
###############################################################################

resource "aws_vpc_endpoint" "eks_api" {
  vpc_id              = var.vpc_id
  service_name        = "com.amazonaws.${var.region}.eks"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = var.subnet_ids
  security_group_ids  = [aws_security_group.runner_sg.id]
  private_dns_enabled = true
  tags = { Name = "eks-api-endpoint-${terraform.workspace}" }
}

###############################################################################
# Instância EC2 ─ GitLab Runner
###############################################################################

data "aws_ami" "amazon_linux2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-kernel-*x86_64-gp2"]
  }
}

resource "aws_instance" "runner" {
  ami                         = data.aws_ami.amazon_linux2.id
  instance_type               = "t3.small"
  subnet_id                   = var.subnet_ids[0]
  vpc_security_group_ids      = [aws_security_group.runner_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.runner_profile.name
  associate_public_ip_address = false

  tags = { Name = "gitlab-runner-${terraform.workspace}" }

  user_data = <<-EOF
    #!/bin/bash
    set -e
    amazon-linux-extras install docker -y
    systemctl enable --now docker

    curl -L --output /usr/local/bin/gitlab-runner \
      https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-linux-amd64
    chmod +x /usr/local/bin/gitlab-runner

    useradd --comment 'GitLab Runner' --create-home gitlab-runner --shell /bin/bash || true
    gitlab-runner install --user=gitlab-runner --working-directory=/home/gitlab-runner
    gitlab-runner start

    gitlab-runner register --non-interactive \
      --url https://gitlab.com/ \
      --registration-token ${var.runner_registration_token} \
      --executor docker \
      --docker-image docker:20.10-dind \
      --description "aws-vpc-runner-${terraform.workspace}" \
      --tag-list "aws-vpc-runner" \
      --run-untagged=false \
      --locked=false \
      --access-level=not_protected
  EOF
}
