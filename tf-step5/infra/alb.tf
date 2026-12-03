####################################
# public ALB: internet <-> ALB <-> WEB ASG
####################################

# 1. LB 생성
resource "aws_lb" "public" {
    load_balancer_type  = "application"
    name                = "${local.project}-public-alb"
    internal            = false # 인터넷 경계, 인터넷 경계 트레픽
    # 보안 그룹
    security_groups = [ aws_security_group.public_alb.id ]
    # 관련 서브넷 -> 서브넷의 ID는 리소스가 생성된 후 확인 가능하므로, 하드코딩이 불가함
    # 반복문을 이용하여 표기 -> 전체는 [] 로 감싸서 자료구조 맞춤
    subnets = [ for subnet in aws_subnet.public: subnet.id ]
    tags = {
        Name = "${local.project}-public-ALB"
    }
}
# 2. LB가 주기적으로 대상 web EC2 상태를 체크하는 설정
resource "aws_lb_target_group" "web" {
    # 기본 정보
    name = "${local.project}-web-tag"
    port = 80
    protocol = "HTTP"
    target_type = "instance"
    vpc_id = aws_vpc.main.id
    # 주기적 점검 내용
    # 태그
    Name = "${local.project}-web-TG"
}
# 3. 80요청 -> 전달, 리스너 구성
resource "aws_lb_listener" "public_http" {
  
}

####################################
# internal ALB: WEB ASG <-> internal ALB <-> WEB ASG
####################################

# 4. LB 생성
resource "aws_lb" "internal" {
    load_balancer_type  = "application"
    name                = "${local.project}-internal-alb"
    internal            = true # 내부용
    # 보안 그룹
    security_groups = [ aws_security_group.internal_alb.id ]
    # 관련 서브넷 -> 서브넷의 ID는 리소스가 생성된 후 확인 가능하므로, 하드코딩이 불가함
    # 반복문을 이용하여 표기 -> 전체는 [] 로 감싸서 자료구조 맞춤
    subnets = [ for subnet in aws_subnet.app: subnet.id ]
    tags = {
        Name = "${local.project}-internal-ALB"
    }
  
}
# 5. LB가 주기적으로 대상 was EC2 상태를 체크하는 설정
resource "aws_lb_target_group" "was" {
  
}
# 6. 8000요청 -> 전달, 리스너 구성
resource "aws_lb_listener" "internal_http" {
  
}