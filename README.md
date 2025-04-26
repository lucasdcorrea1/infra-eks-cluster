
---

# Terraform GitLab Runner na AWS

Este projeto utiliza o Terraform para provisionar a infraestrutura necessária para rodar o GitLab Runner em uma instância EC2 na AWS, com integração ao Amazon EKS (Elastic Kubernetes Service).

## 📦 Infraestrutura

A infraestrutura provisionada inclui:

- **VPC**: Rede privada para isolar os recursos.
- **Subnets**: Sub-redes definidas para alocar a instância EC2 do GitLab Runner.
- **Security Group**: Segurança para a instância EC2, permitindo conexões via SSH e HTTPS.
- **IAM Role**: Permite que a instância EC2 interaja com o Amazon EKS e o Amazon ECR.
- **IAM Instance Profile**: Atribui a IAM Role à instância EC2.
- **EC2**: Instância EC2 que roda o GitLab Runner com auto-registro.

## 🚀 Requisitos

Antes de começar, você precisará ter o seguinte:

- **AWS CLI**: Configurado com credenciais apropriadas.
- **Terraform**: Instalado em sua máquina local.

## 🔧 Como Usar

### 1. Clone este Repositório

```bash
git clone https://github.com/seu_usuario/infra-eks-cluster.git
cd infra-eks-cluster
```

### 2. Configure suas Variáveis

Antes de aplicar a infraestrutura, edite o arquivo `terraform.tfvars` ou passe as variáveis diretamente no comando `terraform apply`:

```hcl
vpc_id          = "vpc-xxxxxxxx"
subnet_ids      = ["subnet-xxxxxxxx", "subnet-xxxxxxxx"]
runner_registration_token = "YOUR_REGISTRATION_TOKEN"
```

### 3. Inicialize o Terraform

O Terraform precisa ser inicializado para baixar os módulos e configurar o backend. Execute:

```bash
terraform init
```

### 4. Verifique o Plano de Execução

Execute o comando abaixo para verificar o que será criado ou alterado na AWS:

```bash
terraform plan
```

### 5. Aplique as Alterações

Se o plano de execução estiver correto, aplique as mudanças:

```bash
terraform apply -auto-approve
```

O Terraform começará a criar os recursos na AWS de acordo com sua configuração.

### 6. Verifique a Instância EC2

Após a execução do Terraform, verifique se a instância EC2 do GitLab Runner foi criada corretamente através do Console da AWS ou da AWS CLI.

```bash
aws ec2 describe-instances --filters "Name=tag:Name,Values=GitLab Runner EC2"
```

## 📂 Estrutura do Repositório

```bash
├── main.tf                   # Arquivo principal com a definição da infraestrutura
├── variables.tf              # Definição de variáveis
├── terraform.tfvars          # Arquivo para configurar valores das variáveis
├── scripts/
│   └── install-runner.sh     # Script de instalação do GitLab Runner na EC2
└── README.md                 # Este arquivo
```

## 🚨 Problemas Conhecidos

- **Erro `InvalidGroup.Duplicate` no Security Group**: Isso ocorre quando já existe um Security Group com o nome fornecido. Tente usar o `terraform.workspace` para garantir nomes únicos entre diferentes workspaces.

- **Erro `EntityAlreadyExists` no IAM Role**: O IAM Role já foi criado em execução anterior. Importe o recurso existente ou exclua o role manualmente.

## 📝 Contribuindo

Contribuições são bem-vindas! Se você tiver melhorias ou correções para o projeto, envie um pull request.

## ⚖️ Licença

Este projeto está licenciado sob a MIT License - veja o arquivo [LICENSE](LICENSE) para mais detalhes.

---