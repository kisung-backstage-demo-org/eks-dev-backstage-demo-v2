# EKS Cluster: backstage-demo (v2)

> Production-ready Amazon EKS cluster managed with Terraform

## 📊 Cluster Information

| Property | Value |
|----------|-------|
| **Cluster Name** | `backstage-demo` |
| **Environment** | `dev` |
| **Region** | `ap-northeast-2` |
| **Kubernetes Version** | `1.31` |
| **Node Instance Type** | `t3.medium` |
| **Node Count** | 2 - 4 nodes |
| **Owner** | `team:platform` |

## 🚀 Quick Start

### Prerequisites

**S3 Bucket for Terraform State** (Required):
```bash
aws s3 mb s3://eks-dev-backstage-demo-v2-tfstate --region ap-northeast-2
aws s3api put-bucket-versioning \
  --bucket eks-dev-backstage-demo-v2-tfstate \
  --versioning-configuration Status=Enabled
```

> ℹ️ **AWS Authentication**: This repository uses the organization-level `AWS_ROLE_TO_ASSUME` secret automatically. No additional secret configuration needed!

### Deploy Cluster

**Automatic Deployment** (Recommended):
```bash
git commit -m "Deploy cluster"
git push origin main
# → Automatically triggers GitHub Actions
```

**Manual Deployment**:
1. Go to [Actions](../../actions/workflows/provision-eks.yaml)
2. Click "Run workflow"
3. Select action: **apply**
4. Click "Run workflow"

**Expected Duration**: 15-20 minutes

### Local Development

```bash
cd infra
terraform init
terraform plan
terraform apply
```

## 🔧 Management

### Access Cluster

```bash
# Update kubeconfig
aws eks update-kubeconfig \
  --name backstage-demo \
  --region ap-northeast-2

# Verify access
kubectl get nodes
kubectl get pods --all-namespaces
```

### Scale Node Group

Edit `infra/main.tf`:
```hcl
min_size     = 3  # Change from 2
max_size     = 6  # Change from 4
desired_size = 4  # Change from 2
```

Commit and push:
```bash
git add infra/main.tf
git commit -m "Scale node group to 3-6 nodes"
git push
```

### Upgrade Kubernetes Version

Edit `infra/main.tf`:
```hcl
cluster_version = "1.32"  # Change from "1.31"
```

Commit and push (cluster upgrade takes ~30 minutes):
```bash
git add infra/main.tf
git commit -m "Upgrade to Kubernetes 1.32"
git push
```

### Destroy Cluster

**⚠️ Warning**: This action is irreversible!

**Via GitHub Actions** (Recommended):
1. Go to [Actions → Provision EKS Cluster](../../actions/workflows/provision-eks.yaml)
2. Click "Run workflow"
3. Select action: **destroy**
4. Click "Run workflow"

**Via CLI**:
```bash
cd infra
terraform destroy -auto-approve
```

## 📁 Repository Structure

```
.
├── infra/
│   ├── main.tf          # EKS cluster (terraform-aws-modules/eks)
│   ├── versions.tf      # Terraform & AWS provider + S3 backend
│   └── .gitignore       # Ignore Terraform state files
├── .github/
│   └── workflows/
│       └── provision-eks.yaml  # CI/CD pipeline (uses org secret)
├── docs/
│   └── index.md         # TechDocs documentation
├── catalog-info.yaml    # Backstage catalog metadata
├── mkdocs.yml          # TechDocs configuration
└── README.md           # This file
```

## 🏗️ Architecture

### Network Configuration
- **VPC**: `sapsali-vpc` (vpc-026395ad36c04f600)
- **Subnets**: Auto-discovered public subnets
- **Endpoint Access**: Public + Private enabled

### Security
- **Security Groups**: Auto-created by EKS module
- **IRSA**: Enabled for pod IAM roles
- **IMDSv2**: Required on all nodes
- **EBS Encryption**: Enabled

### Node Configuration
- **AMI**: Amazon Linux 2 (EKS Optimized)
- **Capacity**: On-Demand instances
- **Disk**: 100GB gp3 encrypted
- **Auto Scaling**: Enabled

## 🔗 Quick Links

- [AWS EKS Console](https://console.aws.amazon.com/eks/home?region=ap-northeast-2#/clusters/backstage-demo)
- [GitHub Actions](../../actions)
- [Backstage Catalog](http://localhost:7007/catalog/default/resource/eks-dev-backstage-demo-v2)
- [Terraform Registry](https://registry.terraform.io/modules/terraform-aws-modules/eks/aws/latest)

## 🎯 Deployment Workflow

```mermaid
graph LR
    A[Git Push] --> B[GitHub Actions]
    B --> C[Terraform Init]
    C --> D[Terraform Plan]
    D --> E[Terraform Apply]
    E --> F[EKS Cluster Ready]
    F --> G[Update kubeconfig]
    G --> H[Deploy Apps]
```

## 📞 Support

- **Owner Team**: `platform`
- **Environment**: `dev`
- **Repository**: [GitHub](https://github.com/kisung-backstage-demo-org/eks-dev-backstage-demo-v2)
- **Documentation**: [TechDocs](http://localhost:7007/docs/default/resource/eks-dev-backstage-demo-v2)

## 🔐 AWS Authentication

This repository uses the **organization-level** `AWS_ROLE_TO_ASSUME` secret:
- ✅ **Automatic**: No per-repository secret setup needed
- ✅ **Secure**: OIDC authentication (no access keys)
- ✅ **Managed**: Centrally controlled by platform team

**Organization Secret**:
```
AWS_ROLE_TO_ASSUME = arn:aws:iam::659775407889:role/GitHubActionsEKSProvisioner
```

---

**Created**: Via [Backstage Scaffolder](http://localhost:7007/create)  
**Managed By**: Terraform + GitHub Actions  
**Version**: v2 (Industry Standard)
