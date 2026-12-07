# vpc
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name = "${locals.cluster_name}-vpc"
  }
}
##################################
# igw
resource "aws_internet_gateway" "public" {
  tags = {
    Name = "${locals.cluster_name}-igw"
  }
  vpc_id = aws_vpc.main.id
}



######################################
# subnet
resource "aws_subnet" "public" {
  for_each          = locals.public_subnets
  availability_zone = each.value.az
  tags = {
    Name = "${locals.cluster_name}-public-${upper(each.key)}"
    # 커스텀 태그 표시 -> 쿠버네티스 식별
    kubernetes.io/role/elb = "1"
  }
  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value
  map_public_ip_on_launch = true # public
}

#######################################
# nat gateway
resource "aws_nat_gateway" "nat" {
  for_each      = locals.az_keys # a존, c존 각각 nat할당
  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.public[each.key].id
  tags = {
    Name = "${locals.cluster_name}-nat-gw-${upper(each.key)}"
  }
  depends_on = [
    aws_internet_gateway.public
  ]
}
#########################################
# route table/association
resource "aws_route_table" "public" {
  tags = {
    Name = "${local.cluster_name}-public-rt"
  }
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.public.id
  }
}
resource "aws_route_table_association" "public" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# app
resource "aws_route_table" "app" {
  tags = {
    Name = "${locals.cluster_name}-app-rt"
  }
  vpc_id = aws_vpc.main.id 
}
resource "aws_route_table_association" "app" {
  for_each       = aws_subnet.app
  subnet_id      = each.value.id
  route_table_id = aws_route_table.app.id
}

# db
resource "aws_route_table" "db" {
  tags = {
    Name = "${locals.cluster_name}-db-rt"
  }
  vpc_id = aws_vpc.main.id 
}
resource "aws_route_table_association" "db" {
  for_each       = aws_subnet.db
  subnet_id      = each.value.id
  route_table_id = aws_route_table.db.id
}