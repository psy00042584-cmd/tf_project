# web ec2 -> asg에 의해 초기구성/ec2 증가 시 사용

resource "aws_launch_template" "web" {
  name_prefix = "${local.project}-web-" # 고정 이름-해시값(수시로 증감을 해도 충돌 x)
  image_id = "data.aws.amazon_linux.id" # ami 리소스 조회하여 적용 data는 리소스랑 다르게 과거에 쓴 조회 코드를 추적을 할수가 있는거였어?
  instance_type = var.instance_type
  vpc_security_group_ids = [ aws_security_group.web.id ]

  # ec2 인스턴스에 접속하는 방식 SSM 접속 지정 (pem x) -> iam.tf
  iam_instance_profile {
    # 커스텀으로 구성한 role을 부여 => ec2 권한, SSM 권한을 가진 role
    name = aws_iam_instance_profile.ec2_ssm.name
  }
  # 서버 구성 후 초기 작업 -> 쉘스크립트 구성 배치(임의 편성, cicd가 없어서 배치)
  # 쉘스크립트 읽어서 -> base64encode 처리 -> user_data 세팅 -> ec2 구성되면 자동 실행 처리
  user_data = base64decode( templatefile("${path.module}/userdata-web.sh.tftpl",
  # 테라폼에 의해 인프라가 구성될 때 internal_alb의 dns 값을 알게 됨 -> 동적으로 배치하여 전달해야함
  { internal_alb_dns = aws_lb.internal.dns_name})
  )
  # 태그
  tag_specifications {
    resource_type = "instance"
    # 기존 태그와 커스텀 내용을 병합하여 태그로 재구성
    tags = merge( local.common_tags, {
        Name = "${local.project}-WEB"
        Tier = "web"
    })
  }
  # 라이프 사이클 -> 삭제 전 생성 -> ec2 숫자 유지시 유용하게 활용
  lifecycle {
    create_before_destroy = true
  }
}

# was ec2
resource "aws_launch_template" "was" {
  name_prefix = "${local.project}-was-" # 고정 이름-해시값(수시로 증감을 해도 충돌 x)
  image_id = "data.aws.amazon_linux.id" # ami 리소스 조회하여 적용 data는 리소스랑 다르게 과거에 쓴 조회 코드를 추적을 할수가 있는거였어?
  instance_type = var.instance_type
  vpc_security_group_ids = [ aws_security_group.was.id ]

  # ec2 인스턴스에 접속하는 방식 SSM 접속 지정 (pem x) -> iam.tf
  iam_instance_profile {
    # 커스텀으로 구성한 role을 부여 => ec2 권한, SSM 권한을 가진 role
    name = aws_iam_instance_profile.ec2_ssm.name
  }
  # 서버 구성 후 초기 작업 -> 쉘스크립트 구성 배치(임의 편성, cicd가 없어서 배치)
  # 쉘스크립트 읽어서 -> base64encode 처리 -> user_data 세팅 -> ec2 구성되면 자동 실행 처리
  user_data = base64decode( templatefile("${path.module}/userdata-was.sh.tftpl",
  # 테라폼에 의해 인프라가 구성될 때 internal_alb의 dns 값을 알게 됨 -> 동적으로 배치하여 전달해야함
  { internal_alb_dns = aws_lb.internal.dns_name})
  )
  # 태그
  tag_specifications {
    resource_type = "instance"
    # 기존 태그와 커스텀 내용을 병합하여 태그로 재구성
    tags = merge( local.common_tags, {
        Name = "${local.project}-WAS"
        Tier = "was"
    })
  }
  # 라이프 사이클 -> 삭제 전 생성 -> ec2 숫자 유지시 유용하게 활용
  lifecycle {
    create_before_destroy = true
  }
}