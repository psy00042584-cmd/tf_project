# EKS Auto Mode 클러스터 생성

resource "aws_eks_cluster" "main" {
  bootstrap_self_managed_addons = false # 부트 스트랩이 뭐야?
  name = local.cluster_name
  version = var.kubernetes_version
  role_arn = aws_iam_role.eks_cluster.arn
  access_config {
    authentication_mode = "API" # 이건 뭐고 rest api는 뭐지?
    bootstrap_cluster_creator_admin_permissions = true
  }
  compute_config {
    enabled = true
    node_pools = [
        "general-purpose",
        "system"
    ]
    node_role_arn = aws_iam_role.eks_auto_mode.arn
  }
  kubernetes_network_config { # 어떤 충돌을 막기위함?
    service_ipv4_cidr = "172.20.0.0/16"
    elastic_load_balancing {
      enabled = true
    }
  }
  storage_config {
    block_storage {
      enabled # 블록 스토리지?
    }
  }
  vpc_config {
    subnet_ids = values(aws_subnet.app)[*].id
    endpoint_private_access = true # 엔드포인트면 rds 접근 방식 말하는건가?
    endpoint_public_access = true
    public_access_cidrs = var.cluster_endpoint_public_access_cidrs # public 주소에도 endpoint가 붙어?
  }
  enabled_cluster_log_types = [
    "api",
    "audit",
    "authenticator",
    "controllerManager",
    "scheduler" # pod증감에 따른 배치인가?
  ]
  tags = {
    Name = local.cluster_name
  }
  depends_on = [ 
    aws_iam_role_policy_attachment.eks_cluster, # 각각 무엇이 선행되어야한다는 건지
    aws_iam_role_policy_attachment.eks_auto_mode,
    aws_route_table_association.app,
    aws_cloudwatch_log_group.eks
   ]
}

# metrics-server addon
resource "aws_eks_addon" "metrics_server" {
  cluster_name = aws_eks_cluster.main.name
  addon_name = "metrics-server"
  resolve_conflicts_on_create = "OVERWRITE" #??
  resolve_conflicts_on_update = "OVERWRITE"
  tags = {
    Name = "${local.cluster_name}-metrics-server"
  }
}