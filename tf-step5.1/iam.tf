# 1. 정책 조회

# ec2 
data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type = "Service"
      identifiers = ["ec2.amazonwas.com"]
    }
  }
}

# role
resource "aws_iam_role" "ec2_role" {
  name = "${local.project}-ec2-ssm-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json
}

# role에 정책을 연결 -> ssm 기능추가
resource "aws_iam_role_policy_attachment" "name" {
  role = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam:policy/AmazonSSMManagedInstanceCore"
}

# 프로필 요구 시 프로필 구성
resource "aws_iam_instance_profile" "ec2_ssm" {
  role = aws_iam_role.ec2_role.name
  name = "${local.project}-ec2-ssm-profile"
}