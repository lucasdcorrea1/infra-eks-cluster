###############################################################################
# runner.tf – provisiona EC2 Ubuntu e registra o GitLab Runner (shell executor)
###############################################################################

# Security Group para o Runner
resource "aws_security_group" "runner_sg" {
  name_prefix = "gitlab-runner-sg-${terraform.workspace}-"
  vpc_id      = var.vpc_id

  # permite todo tráfego de saída
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH para troubleshooting
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS para GitLab e ECR
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# IAM Role para a instância do Runner
resource "aws_iam_role" "runner_role" {
  name               = "gitlab-runner-role-${terraform.workspace}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Principal = { Service = "ec2.amazonaws.com" },
      Action    = "sts:AssumeRole"
    }]
  })
}

# Política mínima para o Runner
resource "aws_iam_role_policy" "runner_policy" {
  name = "gitlab-runner-policy-${terraform.workspace}"
  role = aws_iam_role.runner_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "ecr:GetAuthorizationToken",
          "ecr:BatchGetImage",
          "ecr:GetDownloadUrlForLayer"
        ],
        Resource = "*"
      },
      {
        Effect = "Allow",
        Action = ["eks:DescribeCluster"],
        Resource = "*"
      },
      {
        Effect = "Allow",
        Action = ["logs:CreateLogStream","logs:PutLogEvents","logs:CreateLogGroup"],
        Resource = "*"
      }
    ]
  })
}

# Instance Profile para o Runner
resource "aws_iam_instance_profile" "runner_profile" {
  name = "gitlab-runner-profile-${terraform.workspace}"
  role = aws_iam_role.runner_role.name
}

# AMI Ubuntu 20.04
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }
}

# EC2 Instance – GitLab Runner
resource "aws_instance" "runner" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.small"
  subnet_id                   = var.subnet_ids[0]
  vpc_security_group_ids      = [aws_security_group.runner_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.runner_profile.name
  associate_public_ip_address = true

  tags = {
    Name = "gitlab-runner-${terraform.workspace}"
  }

  user_data = <<-EOF
    #!/bin/bash
    set -e

    apt-get update
    apt-get install -y docker.io curl

    systemctl enable docker
    systemctl start docker

    curl -L --output /usr/local/bin/gitlab-runner \
      https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-linux-amd64
    chmod +x /usr/local/bin/gitlab-runner

    useradd --comment 'GitLab Runner' --create-home gitlab-runner --shell /bin/bash || true
    gitlab-runner install --user=gitlab-runner --working-directory=/home/gitlab-runner
    gitlab-runner start

    gitlab-runner register --non-interactive \
      --url "https://gitlab.com/" \
      --registration-token "${var.runner_registration_token}" \
      --executor shell \
      --description "Runner-Microserviço-${terraform.workspace}" \
      --tag-list "aws-vpc-runner" \
      --run-untagged="false" \
      --locked="false"
  EOF
}

# Variáveis necessárias:
# var.subnet_ids                = [...]
# var.vpc_id                    = "vpc-..."
# var.runner_registration_token = "<token>"
