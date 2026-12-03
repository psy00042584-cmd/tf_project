########################################
# tf 전체에서 사용할 변수를 정의
########################################
# 1. 인프라가 구성될 기본 리전값을 변수로 정의
variable "region" {
  # 서울 리전
  default     = "ap-northeast-2"
  description = "aws내 구성된 인프라 리전"
  type        = string
}

variable "environment" {
  # 서울 리전
  default     = "dev"
  description = "구동환경, 단 workspace로 state 대체 가능"
  type        = string
}

variable "instance_type" {
  default     = "t3.micro"
  description = "WEB/WAS 서비스의 ec2 인스턴스 유형"
  type        = string
}

variable "web_designed_capacity" {
  default     = 2
  description = "WEB 서비스의 ec2 인스턴스 개수"
  type        = number
}

variable "web_designed_capacity" {
  default     = 2
  description = "WAS 서비스의 ec2 인스턴스 개수"
  type        = number
}

variable "my_id" {
  default     = "ai-cp2-09"
  description = "인프라관리자/프로젝트 관리 구분값"
  type        = string
}

# rds-mysql 섹션













# # 2. ec2의 인스턴스 유형 변수로 정의
# variable "instance_type" {
#   default = "t3.micro"
# }

# # 3. pem파일등 키 이름 설정
# variable "key_name" {
#   default = "ai-cp2-09-key"
# }
# # 4. 관리자 표식
# variable "my_id" {
#   default = "ai-cp2-09"
# }