####################################
# web/was 대상으로 ec2의 개수를 최소 2대~ 최대 4대까지 스케일링 관리하도록 구성
# 증감 기준 : CPU 측정(트래픽에 나름 비례한다는 설정) -> 50% 기준 설정(임의) -> EC2 증감 -> Scaling -> 자동처리
####################################

# 1. 증감 대상 web, was asg 각각 생성
resource "aws_autoscaling_group" "web" {
    name = "${local.project}-web-asg"
    # 평시(장애 시) 2대, 트래픽이 몰릴 때는 최대 4대 배치
    min_size = 2
    max_size = 4
    # 기본 디자인 -> 2개 가용영역이므로 최소 총 2개를 배치 적절함
    desired_capacity = var.web_desired_capacity

    # n개의 ec2는 서브넷 가용영역별로 구성
    vpc_zone_identifier = [ for subnet in aws_subnet.app: subnet.id ]
    # 로드 밸런서 타겟 그룹 배치
    target_group_arns =  [ aws_lb_target_group.web.arn ]
    # 헬스체크 타입 => ELB로 지정
    health_check_type = "ELB" # 탄력적 무한 분산 서비스
    # ec2 서버가 구성된 후 서비스를 즉시 안될 수 있음 -> 헬스 체크가 실패할 수 있음 -> 최초 구성/업데이트 등 이슈 -> 특정 시간까지 정상 간주
    health_check_grace_period = 180 # 설정 값
    
    # ASG 에서 Ec2 구성 -> 런치 템플릿 활용 -> 필요 시 찍어내듯 구성
    launch_template {
        # 템플릿 참조 구성
        id = aws_launch_template.web.id
        version = "$Latest"
    }

}
resource "aws_autoscaling_group" "was" {
    name = "${local.project}-web-asg"

}
# 2. 증감 조건 -> CPU 측정 등 각각 생성
resource "aws_autoscaling_policy" "web_cpu" {
  
}
resource "aws_autoscaling_policy" "was_cpu" {
  
}