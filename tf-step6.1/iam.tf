# EKS cluster

# aws_iam_policy_document 정책 조회(data)
data "aws_iam_policy_document" "eks_cluster" {
  statement {
    effect = "Allow"
    actions = [
        "sts:AssumeRole",
        "sts:TagSession"
    ]
    principals {
      type = "Service"
      identifiers = ["eks.amazon.com"]
    }
  }
}

# aws_iam_role
resource "aws_iam_role" "eks_cluster" {
  name = "${local.cluster_name}-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.eks_cluster.json
}

# aws_iam_role_policy_attachment 추가 정책 role 연결
resource "aws_iam_role_policy_attachment" "eks_cluster" {
  for_each = local.eks_cluster_policies
  role = aws_iam_role.eks_cluster.name
  policy_arn = each.value
}

# EKS Auto Mode

# 정책 조회
data "aws_iam_policy_document" "eks_auto_mode" {
  statement {
    effect = "Allow"
    actions = [
        "sts:AssumeRole",
    ]
    principals {
      type = "Service"
      identifiers = ["ec2.amazon.com"] # automode는 ec2 소유인가?
    }
  }
}

# 역할 생성
resource "aws_iam_role" "eks_auto_mode" {
  name = "${local.cluster_name}-auto-mode-role"
  assume_role_policy = data.aws_iam_policy_document.eks_auto_mode
}


# 추가 정책 연결
resource "aws_iam_policy_attachment" "eks_auto_mode" {
  for_each = local.eks_auto_mode_policies
  role = aws_iam_role.eks_auto_mode.name
  policy_arn = each.value # 추가 정책을 local에서 가져온거 같은데 ecr이 뭔지 worker는 뭔지
}