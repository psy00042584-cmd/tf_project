# 버전 -> 향후 계속 카피 사용
terraform {
  required_version = ">=1.10"
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "~>6.0"
    }
  }
}