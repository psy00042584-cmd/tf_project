# RDS 보안그룹

resource "aws_security_group" "rds" {
  vpc_id = aws_vpc.main.id
  name = "${local.cluster_name}-rds-sg"
  tags = {
    Name = "${local.cluster_name}-rds-SG"
  }
  description = "only esk cluster access"
  ingress {
    protocol = "tcp"
    from_port = 3306
    to_port = 3306
    security_groups = [aws_eks_cluster.main.vpc_config[0].cluster_security_group_id]
  }
  egress {
    protocol = "-1"
    from_port = 0
    to_port = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}