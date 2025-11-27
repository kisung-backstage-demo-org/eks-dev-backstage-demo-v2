# EKS Cluster: backstage-demo

Production-ready Amazon EKS cluster managed with Terraform and deployed via Backstage.

## Cluster Overview

This EKS cluster is fully managed using infrastructure-as-code principles with Terraform and automated deployments through GitHub Actions.

### Configuration

- **Cluster Name**: `backstage-demo`
- **Environment**: `dev`
- **Region**: `ap-northeast-2`
- **Kubernetes Version**: `1.31`
- **Node Instance Type**: `t3.medium`
- **Node Count**: 2-4 nodes

### Features

- ✅ Fully managed node groups
- ✅ IRSA (IAM Roles for Service Accounts)
- ✅ Public and private endpoint access
- ✅ EBS encryption
- ✅ IMDSv2 enforced
- ✅ Auto-scaling enabled

## Getting Started

For detailed instructions, see the [README](https://github.com/kisung-backstage-demo-org/eks-dev-backstage-demo-v2/blob/main/README.md).

### Quick Access

```bash
# Configure kubectl
aws eks update-kubeconfig --name backstage-demo --region ap-northeast-2

# Verify cluster
kubectl cluster-info
kubectl get nodes
```

## Links

- [AWS EKS Console](https://console.aws.amazon.com/eks/home?region=ap-northeast-2#/clusters/backstage-demo)
- [GitHub Repository](https://github.com/kisung-backstage-demo-org/eks-dev-backstage-demo-v2)
- [GitHub Actions](https://github.com/kisung-backstage-demo-org/eks-dev-backstage-demo-v2/actions)
