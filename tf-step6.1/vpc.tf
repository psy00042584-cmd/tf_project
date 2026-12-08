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

