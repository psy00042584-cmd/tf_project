# 1. locals : 반복적인 부분 정의
locals {
    security_groups = {
        web = {
            ingress ={
                ssh ={
                    prot =22,
                    cidr =["0.0.0.0/0"]
                }
                http ={
                    prot =80,
                    cidr =["0.0.0.0/0"]
                }
            }
        }
        was = {
            ingress ={
                # web => was
                ssh ={
                    prot =22,
                    cidr =["0.0.0.0/0"]
                }
                # web -> 진입 -> 방식 변경
                # tcp ={
                #     prot =8000,
                #     cidr =["0.0.0.0/0"]
                # }
            }
        }
        db  = {
            ingress ={
                # 관리 : web => db
                ssh ={
                    prot =22,
                    cidr =["0.0.0.0/0"]
                }
                # web -> 진입 -> 방식 변경
                # tcp ={
                #     prot =8000,
                #     cidr =["0.0.0.0/0"]
                # }
            }
        }
    }
}
# 2. sg 구성

# 3. Web -> Was Role 선언

# 4. Web -> DB Role 선언