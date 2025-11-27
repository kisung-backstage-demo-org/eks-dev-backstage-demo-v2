# ========================================
# Local Variables
# ========================================
locals {
  cluster_name = "backstage-demo"
  environment  = "dev"
  region       = "ap-northeast-2"
  
  tags = {
    Environment = local.environment
    Terraform   = "true"
    ManagedBy   = "backstage"
    ClusterName = local.cluster_name
  }
}

# ========================================
# Data Sources
# ========================================
data "aws_vpc" "existing" {
  id = "vpc-0e40b70b31c2e943e"  # sapsali-vpc (10.0.0.0/16)
}

# ========================================
# EKS Cluster
# ========================================
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = local.cluster_name
  cluster_version = "1.31"
  
  # Network Configuration - Use sapsali-vpc PUBLIC subnets
  vpc_id     = data.aws_vpc.existing.id
  subnet_ids = [
    "subnet-04ee05b0b73b2cdd4",  # sapsali-subnet-public1-ap-northeast-2a (10.0.0.0/20)
    "subnet-055d97cc9d4528505",  # sapsali-subnet-public2-ap-northeast-2b (10.0.16.0/20)
  ]
  
  # Cluster Endpoint Access
  cluster_endpoint_public_access  = true
  cluster_endpoint_private_access = true
  
  # OIDC Provider for IRSA
  enable_irsa = true
  
  # Cluster Access
  enable_cluster_creator_admin_permissions = true
  
  # Cluster Addons
  cluster_addons = {
    coredns = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
    vpc-cni = {
      most_recent = true
    }
  }
  
  # Node Groups
  eks_managed_node_groups = {
    default = {
      name = "${local.cluster_name}-node-group"
      
      instance_types = ["t3.medium"]
      capacity_type  = "ON_DEMAND"
      
      min_size     = 2
      max_size     = 4
      desired_size = 2
      
      # Use Amazon Linux 2 EKS Optimized AMI
      ami_type = "AL2_x86_64"
      
      # CRITICAL: Specify subnets at node group level
      subnet_ids = [
        "subnet-04ee05b0b73b2cdd4",  # sapsali-subnet-public1-ap-northeast-2a
        "subnet-055d97cc9d4528505",  # sapsali-subnet-public2-ap-northeast-2b
      ]
      
      # Disk Configuration
      block_device_mappings = {
        xvda = {
          device_name = "/dev/xvda"
          ebs = {
            volume_size           = 100
            volume_type           = "gp3"
            encrypted             = true
            delete_on_termination = true
          }
        }
      }
      
      # Metadata Options (IMDSv2)
      metadata_options = {
        http_endpoint               = "enabled"
        http_tokens                 = "required"
        http_put_response_hop_limit = 2
      }
      
      tags = merge(local.tags, {
        NodeGroup = "default"
      })
    }
  }
  
  tags = local.tags
}

# ========================================
# Outputs
# ========================================
output "cluster_id" {
  description = "EKS cluster ID"
  value       = module.eks.cluster_id
}

output "cluster_endpoint" {
  description = "Endpoint for EKS control plane"
  value       = module.eks.cluster_endpoint
}

output "cluster_security_group_id" {
  description = "Security group ID attached to the EKS cluster"
  value       = module.eks.cluster_security_group_id
}

output "cluster_name" {
  description = "Kubernetes Cluster Name"
  value       = module.eks.cluster_name
}

output "cluster_certificate_authority_data" {
  description = "Base64 encoded certificate data required to communicate with the cluster"
  value       = module.eks.cluster_certificate_authority_data
  sensitive   = true
}

output "oidc_provider_arn" {
  description = "ARN of the OIDC Provider for EKS"
  value       = module.eks.oidc_provider_arn
}
