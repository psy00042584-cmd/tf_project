###############################
# RDS 서비스 구성, mysql 제품 생성
# RDS Mysql Multi-AZ
# 비번을 AWS Secrets Manager 사용하여 관리
###############################
# db 전용 서브넷 그룹
resource "aws_db_subnet_group" "mysql" {
    name = "${lower(local.project)}-db-subnet-group"
    subnet_ids = [ for subnet in aws_subnet.db: subnet.id ]
    tags = {
      Name = "${local.project}-DB-SUBNET-GROUP"
    }
}
# db 인스턴스 생성
resource "aws_db_instance" "mysql" {
    # 다른 인스턴스와 구분 값(이름)
    identifier = "${lower(local.project)}-mysql"
    # 엔진
    engine = "mysql"
    # 인스턴스 유형
    instance_class = var.db_instance_class

    # 저장공간 -> 20 Gib ~ 6133
    allocated_storage = 20
    # 최대 증가 가능 값 지정(필요시 자동증가)
    max_allocated_storage = 100
    # 범용 스토리지
    storage_type = "gp3"
    # 스냅샷 사용 시 암호화 설정
    storage_encrypted = true

    # 초기 db 명
    db_name = var.db_name
    # 초기 사용자 명 -> 현재는 관리자 명
    username = var.db_username
    # 초기 비번 직접 설정 => AWS Secrets Manager(최대보안)
    manage_master_user_password = true

    # db의 위치 => vpc, secrete group, subnet, multi-az
    # AZ-a: primary mysql (운영용)
    # AZ-c: standby mysql (장애시 대응용)
    multi_az = true
    # 퍼블릭 ip 설정 -> 인터넷 등 외부 엑세스 X
    publicly_accessible = false
    # 서브넷 그룹
    db_subnet_group_name = aws_db_subnet_group.mysql.name
    # 보안그룹
    vpc_security_group_ids = [ aws_security_group.rds.id ]
    # 백업 기간
    backup_retention_period = 7
    # 백업 수행 시간, UTC 기준, 한국시간 +9시간 필요(타임존 세팅, 더해서 계산)
    backup_window = "18:00-19:00"
    # RDS 패치시간
    maintenance_window = "sun:19:00-sun:20:00"

    # 삭제 방지 등
    deletion_protection = false #방지 안함(현재는 IaC에 의해 생성되는 인프라와 라이프 사이클 같이 진행)
    # 삭제 시 스냅샷
    skip_final_snapshot = true # 스냅샷 안함
    # rds의 변경사항 발생시 즉시 반영
    apply_immediately = true

    # 태그
    tags = {
      Name = "${local.project}-rds-mysql"
    }

}