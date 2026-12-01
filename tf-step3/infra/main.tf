resource "aws_security_group" "ai-cp2-09-sg" {
  name = "ai-cp2-09-sg"
  description = "ai-cp2-09 security group"
  # TODO 커스텀 vpc로 교체
  vpc_id = aws_vpc.ai-cp2-09-vpc.id
  ingress {
    protocol = "tcp"
    from_port = 22  # 허용할 포트 범위의 시작번호
    to_port = 22    # 허용할 포트 범위의 끝 번호
    cidr_blocks =[ "222.108.125.33/32" ]
    description = "SSH"
  }
  ingress {
    protocol = "tcp"
    from_port = 80
    to_port = 80
    cidr_blocks=["0.0.0.0/0"] # 전세계로 개방
    description = "HTTP"

  }
  egress {
    protocol = "-1"
    from_port = 0
    to_port = 0
    cidr_blocks = ["0.0.0.0/0"]

  }
}
data "aws_ami" "amazon_linux" {
    most_recent = true
    owners = ["amazon"]
    filter {
      name = "name"
      values =["al2023-ami-*"]
    }
    filter {
      name ="architecture"
      values = ["x86_64"]
    }
  
}
resource "aws_instance" "ai-cp2-09-ec2" {
    tags = {
      Name = "ai-cp2-09-ec2"
    }
    ami = data.aws_ami.amazon_linux.id
    instance_type = var.instance_type
    key_name = var.key_name
    # TODO 커스텀 vpc의 서브넷으로 지정, ec2 리소스가 위치할 서브넷 지정
    subnet_id = aws_subnet.public.id
    vpc_security_group_ids = [
        aws_security_group.ai-cp2-09-sg.id
    ]
    # user)data: EC2 생성 후 초기 수행 스크립트 작성
    # Ec2 생성 후 초기 스크립트 작성
    # #!/bin/bash: bash 쉘을 이용하여 아래 명령을 수행하라
    # 아마존 리눅스(레드햇 계열) -> 패키지 관리자 (dnf)
    # <<-EOF...EOF : 여러줄 문자열을 한번에 스크립트 혹은 파일로 전달
    # ec2-instance- connect: 브라우저에 ec2에 접속시 필요한 패키지
    user_data = <<-EOF
      #!/bin/bash
      dnf install -y ec2-instance-connect
    EOF
}
resource "aws_eip" "ai-cp2-09-eip" {
    instance = aws_instance.ai-cp2-09-ec2.id
    domain = "vpc"
  
}