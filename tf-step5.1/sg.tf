# ALB 인바운드 80 포트
resource "aws_security_group" "public_alb" {
    vpc_id = aws_vpc.main.id
    name = "${local.project}-public-alb-sg"
    tags = {
      Name = "${local.project}-public-alb-SG"
    }
    ingress {
        description = "HTTP from internet"
        protocol = "tcp"
        from_port = 80
        to_port = 80
        cidr_blocks = [ "0.0.0.0/0" ]
        security_groups = [ aws_security_group.public_alb.id]
    }
    egress {
        protocol = "-1"
        from_port = 0
        to_port = 0
        cidr_blocks = [ "0.0.0.0/0" ]
    }
}
# web: 인바운드 80 포트
resource "aws_security_group" "web" {
    vpc_id = aws_vpc.main.id
    name = "${local.project}-web-sg"
    tags = {
      Name = "${local.project}-web-SG"
    }
    ingress {
        description = "HTTP from public ALB"
        protocol = "tcp"
        from_port = 80
        to_port = 80
        security_groups = [ aws_security_group.public_alb.id ]
    }
    egress {
        protocol = "-1"
        from_port = 0
        to_port = 0
        cidr_blocks = [ "0.0.0.0/0" ]
    }
}
# internal ALB: 인바운드 8000 포트
resource "aws_security_group" "internal_alb" {
    vpc_id = aws_vpc.main.id
    name = "${local.project}-internal-alb-sg"
    tags = {
      Name = "${local.project}-internal-alb-SG"
    }
    ingress {
        description = "was request from web"
        protocol = "tcp"
        from_port = 8000
        to_port = 8000
        security_groups = [ aws_security_group.web.id ]
    }
    egress {
        protocol = "-1"
        from_port = 0
        to_port = 0
        cidr_blocks = [ "0.0.0.0/0" ]
    }
}

# was: 인바운드 80 포트
resource "aws_security_group" "was" {
    vpc_id = aws_vpc.main.id
    name = "${local.project}-was-sg"
    tags = {
        Name = "${local.project}-was-sg"
    }
    ingress {
        description = "application traffic from internal alb"
        protocol = "tcp"
        from_port = 8000
        to_port = 8000
        security_groups = [ aws_security_group.internal_alb.id ]
    }
    egress {
        protocol = "-1"
        from_port = 0
        to_port = 0
        cidr_blocks = [ " 0.0.0.0/0" ]
    }
}
# rds 인바운드 3306
resource "aws_security_group" "rds" {
    vpc_id = aws_vpc.main.id
    name = "${local.project}-rds-sg"
    tags = {
      Name = "${local.project}-rds-sg"
    }
    ingress {
        description = "mysql traffic(sql) from was"
        protocol = "tcp"
        from_port = 3306
        to_port = 3306
        security_groups = [ aws_security_group.was.id ]
    }
    egress {
        protocol = "-1"
        from_port = 0
        to_port = 0
        cidr_blocks = [ "0.0.0.0/0" ]
    }
}
