####################################
# tf 전체에서 사용한 변수 정의
####################################
variable "aws_region" {
  default     = "ap-northeast-2"
  description = "AWS내 구성된 인프라의 리전"
  type        = string
}
variable "environment" {
  default     = "dev"
  description = "구동환경. 단 workspace로 state 대체 가능"
  type        = string
}
variable "project_name" {
  default     = "ai-cp2-09-eks-auto"
  description = "리소스에 적용할 프로젝트명"
  type        = string
}

# vpc, subnet(2개), AZ, CIDR 배치

variable "vpc_cidr" {
  default     = "10.0.0.0/16"
  description = "VPC의 CIDR 블럭 값, 앞 2자리 고정"
  type        = string
}
variable "availability_zone" {
  default     = ["ap-northeast-2a", "ap-northeast-2c"]
  description = "Multi AZ 구성에 사용할 가용 영역 2개"
  type        = list(string)
}
variable "public_subnets_cidrs" {
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
  description = "public subnet CIDR 목록"
  type        = list(string)
}
variable "app_subnets_cidrs" {
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
  description = "pod용 private subnet CIDR 목록"
  type        = list(string)
}
variable "db_subnets_cidrs" {
  default     = ["10.0.21.0/24", "10.0.22.0/24"]
  description = "rds 전용 private subnet CIDR 목록"
  type        = list(string)
}