# LB 생성
resource "aws_lb" "public" {
    load_balancer_type = "application"
    name = "${local.project}-p-alb"
    internal = false
    security_groups = [ aws_security_group.internal_alb.id]
    subnets = [ for subnet in aws_subnet.public: subnet.id]
    tags = {
        Name = "${local.project}-p-ALB"
    }
}

# LB가 주기적으로 대상 web EC2 상태를 체크하는 설정
resource "aws_lb_target_group" "web" {
    name = "${local.project}-web-tag"
    port = 80
    protocol = "HTTP"
    target_type = "instance"
    vpc_id = aws_vpc.main.id

    # 주기적 점검 내용
    health_check {
      enabled = true
      path = "/health"
      protocol = "HTTP"
      matcher = 200
      interval = 30
      timeout = 5
      healthy_threshold = 2
      unhealthy_threshold = 2
    }
    tags = {
      Name = "${local.project}-web-TG"
    }
}

# 80요청 -> 전달, 리스너 구성
resource "aws_lb_listener" "public_http" {
    port = 80
    protocol = "HTTP"
    # arn(Amazon Resource Name): 리소스 식별하는 고유한 이름(식별자)
    #   리전, 서비스 명, 계정, 리소스 정보 세팅
    # id: 리소스 고유한 번호 값
    load_balancer_arn =aws_lb.public.arn
    # 요청 -> ALB -> forward(전달) -> web 전달됨
    default_action {
      type = "forward"
      target_group_arn = aws_lb_target_group.web.arn
    }
}



# internal ALB: WEB ASG <-> internal ALB <-> WEB ASG

# LB 생성
resource "aws_lb" "internal" {
    load_balancer_type = "application"
    name = "${local.project}-i-alb"
    internal = true
    # 보안그룹
    security_groups = [ aws_security_group.internal_alb.id]
    subnets = [ for subnet in was_subnet.public: subnet.id]
    tags = {
      Name = "${local.project}-p-ALB"
    }
}

# LB가 주기적으로 대상 web EC2 상태를 체크하는 설정
resource "aws_lb_target_group" "was" {
    name = "${local.project}-was-tag"
    port = 8000
    protocol = "HTTP"
    target_type = "instance"
    vpc_id = aws_vpc.main.id

    # 주기적 점검 내용
    health_check {
      enabled = true
      path = "/health" # 체크하는 URL
      protocol = "HTTP"
      matcher = 200
      interval = 30
      timeout = 5
      healthy_threshold = 2
      unhealthy_threshold = 2
    }
    # 태그
    tags = {
      Name = "${local.project}-was-TG"
    }
}

# 8000요청 -> 전달 리스너 구성
resource "aws_lb_listener" "internal_http" {
  port = 8000
  protocol = "HTTP"
  load_balancer_arn = aws_lb.internal.arn
  # web 요청 -> internal ALB -> forward (전달) -> was 전달됨
  default_action {
    type = "forward"
    target_group_arn = was_lb_target_group.was.arn
  }
}