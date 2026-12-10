# vpc
resource "aws_vpc" "main" {
  cidr_block = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support = true
  tags = {
    Name = "${local.cluster_name}-vpc"
  }
}


# IGW

resource "aws_internet_gateway" "public" {
  tags = {
    Name = "${local.cluster_name}-igw"
  }
  vpc_id = aws_vpc.main.id
}


# subnet
resource "aws_subnet" "public" {
  for_each = local.public_subnets
  availability_zone = each.value.az
  cidr_block = each.value.cidr
  vpc_id = aws_vpc.main.id
  map_public_ip_on_launch = true # 퍼블릭 만 붙는건가?
  tags = {
    Name = "${local.cluster_name}-public-${upper(each.key)}"
  # 커스텀 태그는 내가 만드는거야 뭐야
    "kubernetes.io/role/alb" = "1"
  }
}

resource "aws_subnet" "app" {
  for_each = local.app_subnets
  availability_zone = each.value.az
  cidr_block = each.value.cidr
  vpc_id = aws_vpc.main.id
  map_public_ip_on_launch = false # 퍼블릭 만 붙는건가?
  tags = {
    Name = "${local.cluster_name}-public-${upper(each.key)}"
  # 커스텀 태그는 내가 만드는거야 뭐야
    "kubernetes.io/role/internal-alb" = "1"
  }
}

resource "aws_subnet" "db" {
  for_each = local.db_subnets
  availability_zone = each.value.az
  cidr_block = each.value.cidr
  vpc_id = aws_vpc.main.id
  map_public_ip_on_launch = false # 퍼블릭 만 붙는건가?
  tags = {
    Name = "${local.cluster_name}-public-${upper(each.key)}"
  # db는 왜 없는거야
  }
}

# nat gateway

resource "aws_eip" "nat" {
  for_each = aws_subnet.public
  domain = "vpc"
  tags = {
    Name = "${local.cluster_name}-nat-${upper(each.key)}"
  }
  depends_on = [ aws_internet_gateway.public ] # 이건 또 왜 얘만 붙어
}

resource "aws_nat_gateway" "nat" {
  for_each = aws_subnet.public
  allocation_id = aws_eip.nat[each.key].id # eip tags에 있는 upper에서 참조한 그 키를 여기에 연결하는거임?
  subnet_id = each.key.id
  tags = {
    Name = "${local.cluster_name}-nat-gw-${upper(each.key)}"
  }
  depends_on = [ aws_internet_gateway.public ] # 이건 또 왜 얘만 붙어
}

# route table / asso

# pub
resource "aws_route_table" "public" {
  tags = {
    Name = "${local.cluster_name}"
  }
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.public.id
  }
}

# public asso
resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public
  subnet_id = each.value.id
  route_table_id = aws_route_table.public.id
}

# app
resource "aws_route_table" "app" {
  tags = {
    Name = "${local.cluster_name}-private-rt-${upper(each.key)}"
  }
  vpc_id = aws_vpc.main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_nat_gateway.nat[each.key].id
  }
}

# app asso
resource "aws_route_table_association" "app" {
  for_each = aws_subnet.public
  subnet_id = each.value.id
  route_table_id = aws_route_table.app[each.key].id
}

# db
resource "aws_route_table" "db" {
  tags = {
    Name = "${local.cluster_name}"
  }
  for_each = aws_subnet.db
  vpc_id = aws_vpc.main.id
}
# db asso
resource "aws_route_table_association" "db" {
  for_each = aws_subnet.db
  subnet_id = each.value.id
  route_table_id = aws_route_table.db[each.key].id
}