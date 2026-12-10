# 반복 상수값들, 조합 문자열 등 구성

locals {
  cluster_name = "${var.project_name}-${var.environment}-ct"
  az_keys = ["a","c"]
  public_subnets = {
    for index, key in local.az_keys : key => {
        az = var.var.availability_zones[index]
        cidr = var.var.public_subnet_cidrs[index]
    } # 갑자기 화살표 무슨일이고 얘는 왜 뭐 괄호 안들어가고 for로 묶여있어 어떻게 꺼내오겠다는 생각이야?
  }

  app_subnets = {
    for index, key in local.az_keys : key => {
        az = var.var.availability_zones[index]
        cidr = var.var.public_subnet_cidrs[index]
    }
  }
  db_subnets = {
    for index, key in local.az_keys : key => {
        az = var.var.availability_zones[index]
        cidr = var.var.public_subnet_cidrs[index]
    }
  }
  # 공용 태그
  common_tags = {
    Project = var.project_name
    Environment = var.environment
    ManageBy = "Terraform"
  }
}

# EKS Cluster 관련 추가 정책등

locals {
  eks_cluster_policies = {
    cluster        = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
    compute        = "arn:aws:iam::aws:policy/AmazonEKSComputePolicy"
    block_storage  = "arn:aws:iam::aws:policy/AmazonEKSBlockStoragePolicyV2"
    load_balancing = "arn:aws:iam::aws:policy/AmazonEKSLoadBalancingPolicy"
    networking     = "arn:aws:iam::aws:policy/AmazonEKSNetworkingPolicy"
  } # 이건 뭐 주소야?
}

# 워커노드 관련, ECR Pull관련 추가 정책등
locals {
  eks_auto_mode_policies = {
    worker = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodeMinimalPolicy"
    ecr    = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
  }
}

# ECR 저장소 하나로 묶음 -> 반복
locals {
  ecr_repositories = {
    web = aws_ecr_repository.web.name
    was = aws_ecr_repository.was.name
  }
}