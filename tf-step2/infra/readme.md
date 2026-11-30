# 초반 세팅
- 좌측 하단 main 버튼에서 브랜치 새로 생성
- 브랜치 변경해서 저장

# 목표
 - 테라폼 작성시 사용하는 주요 문법
# 구조1
```
/tf-step2
    L version.tf    : 테라폼 작성시 사용되는 s/w의 버전, 필수
    L provider.tf   : aws 공급자에 대한 정보 기술, 필수
L readme.md         : 설명 파일
```
# 실행(인프라 구성 절차)
- 현재 위치 + 인프라 구성 파일의 경로에 따라(-chdir) 옵션 사용할 수 있음
- 초기화
```
# ps
terraform -chdir=./tf-step2/infra init
terraform -chdir="C:\Users\Dell 3571\Desktop\workspaces\tf_project\tf-step2\infra" init
# chdir (디렉토리 변경)

# cmd or mac terminal or git bash
terraform -chdir=./tf-step2/infra init
```
# 구조2
```
/tf-step2
    L version.tf
    L provider.tf
    L variable.tf                   : 변수 정의
    L terraform.tfvars, dev.tfvars  : 변수 정의 
L readme.md         
```
# 변수(variable)
- 타입 -> 값의 형태로 결정
    ```
    string, number, bool, list, map, object
    ```
- 의미
    - 재사용되는 값을 변수로 정의하여 일괄관리 활용
        - 여러 tf 파일에 걸쳐서 사용 가능
        - 실행
        # 포멧 맞추기
        terraform "-chdir =./tf-step2/infra" fmt
        #
        terraform "-chdir=./tf-step2/infra" validate
        #
        terraform "-chdir=./tf-step2/infra" plan
        #
        terraform -chdir =./tf-step2/infra apply



    - 외부(tf이외)에서 받아오는 값(*.tfvars), 입력 값 대응(-var 옵션)
        - CLI 적용시 변수값 전달 (테스트) => "- var" 적용
        
        ```
        terraform -chdir =./tf-step2/infra apply -var = "age=99" -var="is_old=true" # 위에 네개 잡고 여기로 오세요

        ```
        - tfvars : 외부에서 환경변수로 직접 설정한 값 (기본 값)
        ```
            # 기본적으로 읽어서 변수로 설정
            # 변수로 선언되어 있어야 의미를 가진다
            # validate 처리시 경고는 발생하나 오류는 아님, 처리를 못할 뿐
                environment = "dev"
                instance_count = 1
                # 변수로 선언되어 있음으로 반영되었음 (50이란 값으로 최종)
                age = 50
        ```
        - tf 파일에서 중복되는 변수가 있다면 tf에서 커스텀