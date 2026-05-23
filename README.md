# infra-eks-cluster

[![Terraform](https://img.shields.io/badge/Terraform-1.5+-7B42BC?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-EC2%2FEKS%2FIAM-FF9900?logo=amazon-aws&logoColor=white)](https://aws.amazon.com/)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

Terraform configuration that provisions the AWS infrastructure for running a **GitLab Runner** on EC2, with IAM permissions to interact with **Amazon EKS** and **Amazon ECR** — the CI/CD foundation behind the [Whodo](https://whodo.com.br/) microservices.

## What this provisions

- **Security Group** — allows SSH (22) and HTTPS (443) for the runner instance.
- **IAM Role + Instance Profile** — grants the EC2 instance permission to interact with EKS/ECR.
- **AMI lookup** — picks the latest Ubuntu 20.04 LTS image (Canonical).
- **EC2 instance** — runs the GitLab Runner with auto-registration on boot.
- **Workspaces-aware naming** — resources are suffixed with `terraform.workspace` and a random ID to avoid collisions across environments.

## Requirements

- [Terraform](https://www.terraform.io/downloads) **1.5+**
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) configured with credentials that can create EC2 / IAM resources.
- An existing VPC and subnets in `sa-east-1` (or override `region` via variables).
- A GitLab Runner registration token (Group or Project level).

## Variables

Defined in `variables.tf`:

| Variable                  | Type            | Default        | Description                                  |
| ------------------------- | --------------- | -------------- | -------------------------------------------- |
| `region`                  | string          | `sa-east-1`    | AWS region                                   |
| `cluster_name`            | string          | `whodo-cluster`| Logical cluster name                         |
| `vpc_id`                  | string          | —              | VPC where the runner is deployed             |
| `subnet_ids`              | list(string)    | —              | Subnets eligible for the runner              |
| `runner_registration_token` | string        | —              | GitLab Runner registration token             |

> Sensitive values (`runner_registration_token`, `vpc_id`, `subnet_ids`) should be passed via `terraform.tfvars` (git-ignored) or environment variables (`TF_VAR_*`), **never** committed.

## Usage

```bash
git clone https://github.com/lucasdcorrea1/infra-eks-cluster.git
cd infra-eks-cluster

# Provide sensitive values (this file is git-ignored)
cat > terraform.tfvars <<EOF
vpc_id                    = "vpc-xxxxxxxx"
subnet_ids                = ["subnet-xxxxxxxx", "subnet-yyyyyyyy"]
runner_registration_token = "REPLACE_ME"
EOF

terraform init
terraform plan
terraform apply
```

Verify the runner instance after apply:

```bash
aws ec2 describe-instances --filters "Name=tag:Name,Values=GitLab Runner EC2"
```

## Repository layout

```
.
├── provider.tf       # AWS provider configuration
├── versions.tf       # Terraform and provider version pinning
├── variables.tf      # Variable declarations
├── runner.tf         # Security Group, IAM, AMI lookup, EC2 instance
└── .gitlab-ci.yml    # CI pipeline definition
```

## Known issues

- **`InvalidGroup.Duplicate` on the security group** — happens when a security group with the same name already exists. Using `terraform.workspace` in the prefix avoids the collision across workspaces.
- **`EntityAlreadyExists` on the IAM role** — the role is left over from a previous apply. Either `terraform import` it or delete it manually before re-applying.

## Author

**Lucas Damas Correa**
- GitHub: [@lucasdcorrea1](https://github.com/lucasdcorrea1)
- LinkedIn: [lucas-damas](https://www.linkedin.com/in/lucas-damas/)

Released under the [MIT License](LICENSE).
