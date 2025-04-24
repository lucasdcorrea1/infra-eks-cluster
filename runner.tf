# 📦 Security Group do Runner
resource "aws_security_group" "runner_sg" {
  name   = "gitlab-runner-sg-v3-${terraform.workspace}"  # Usando workspace para garantir nomes únicos
  vpc_id = var.vpc_id

  # Bloco de egress
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Bloco de ingress para SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Bloco de ingress para HTTPS
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 🔐 IAM Role para o Runner
resource "aws_iam_role" "runner_role" {
  name               = "gitlab-runner-role-v3-${terraform.workspace}"  # Usando workspace para garantir nomes únicos
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# 📎 Attach de políticas necessárias
resource "aws_iam_role_policy_attachment" "runner_policies" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  ])

  role       = aws_iam_role.runner_role.name
  policy_arn = each.value
}

# 👤 Instance Profile para o runner
resource "aws_iam_instance_profile" "runner_instance_profile" {
  name = "gitlab-runner-profile-v3-${terraform.workspace}"  # Usando workspace para garantir nomes únicos
  role = aws_iam_role.runner_role.name
}

# 🚀 EC2 do GitLab Runner com auto-registro
resource "aws_instance" "runner_instance" {
  ami                    = data.aws_ami.ubuntu.id  # Usando data source para obter a AMI correta
  instance_type          = "t3.micro"
  subnet_id              = element(var.subnet_ids, 0)
  vpc_security_group_ids = [aws_security_group.runner_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.runner_instance_profile.name

  user_data = base64encode(templatefile("${path.module}/scripts/install-runner.sh", {
    registration_token = var.runner_registration_token
  }))

  tags = {
    Name = "GitLab Runner EC2"
  }
}

# 📥 Data source para obter a AMI do Ubuntu 22.04 LTS na região sa-east-1
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]  # ID do proprietário da Canonical

  filter {
    name   = "name"
    values = ["ubuntu-*-22.04-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}
