#########################
# web ec2 -> asg에 의해 초기구성/ec2 증가 시 사용
#########################
resource "launch_template" "web" {
    name_prefix = "${local.project}-web-"   # 고정이름-해시값 (수시로 증감을 해도 충돌 x)
    image_id    = "data.aws.amazon_linux.id" # ami 리소스 조회하여 적용
}

#########################
# was ec2
#########################
resource "launch_template" "web" {
  
}