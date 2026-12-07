resource "aws_db_subnet_group" "mysql" {
  name = "${lower(local.project)}-db-subnet-group"
  subnet_ids = [ for subent in aws_subnet.db: subnet.id]
  tags = {
    Name = "${local.project}-DB-SUBNET-GROUP"
  }
}

# db 인스턴스 생성
resource "aws_db_instance" "mysql" {
  identifier = "${lower(local.project)}-mysql"
  engine = "mysql"
  instance_class = var.db_instance_class
  # 저장 공간 -> 20Gib ~ 6133
  allocated_storage = 20
  # 최대 증가 가능 값 지정 (필요시 자동화)
  max_allocated_storage = 100
  # 범용 스토리지
  storage_type = "gp3"
  storage_encrypted = true
  # 초기 db명
  db_name = var.db_name
  username = var.db_username
  manage_master_user_password = true

  #db의 위치 => vpc, secrete group, subnet, multi-az
  multi_az = true
  publicly_accessible = false
  # 서브넷 그룹
  db_subnet_group_name = aws_db_subnet_group.mysql.name
  # 보안그룹
  vpc_security_group_ids = [ aws_security_group.rds.id ]
  backup_retention_period = 7
  backup_window = "18:00-19:00"
  maintenance_window = "sun:19:00-sun:20:00"
  # 삭제 방지 등
  deletion_protection = false
  # 삭제 시 스냅샷
  skip_final_snapshot = true
  # rds의 변경 사항 발생시 즉시 반영
  apply_immediately = true

  # 태그
  tags = {
    Name = "${local.project}-rds-mysql"
  }
}