# vpc
resource "aws_vpc" "main" {
    cidr_block = "10.0.0.0/16"
    enable_dns_hostnames = true
    enable_dns_support = true
    tags = {
        Name = "${local.project}-vpc"
    }
}

# subnet
resource "aws_subnet" "public" {
    for_each = local.public_subnets
    availability_zone = local.azs[each.key]
    tags = {
      Name = "${local.project}-public-${upper(each.key)}"
    }
    vpc_id = aws_vpc.main.id
    cidr_block = each.value
    map_public_ip_on_launch = true
}

resource "aws_subnet" "app" {
    for_each = local.app_subnets
    availability_zone = local.azs[each.key]
    tags = {
      Name = "${local.project}-app-${upper(each.key)}"
    }
    vpc_id = aws_vpc.main.id
    cidr_block = each.value
    map_public_ip_on_launch = false
}

# db/rds sub
resource "aws_subnet" "db" {
    for_each = local.db_subnets
    availability_zone = local.azs[each.key]
    tags = {
      Name = "${local.project}-db-${upper(each.key)}"
    }
    vpc_id = aws_vpc.main.id
    cidr_block = each.value
    map_public_ip_on_launch = false
}

# public igw
resource "aws_internal_gateway" "public" {
    tags = {
        Name = "${local.project}-public-igw"
    }
    vpc_id = aws_vpc.main.id
}

# route table
resource "aws_route_table" "public" {
    tags = {
      Name = "${local.project}-public-rt"
    }
    vpc_id = aws_vpc.main.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.public.id
    }
}

# public route table asso
resource "aws_route_table_association" "public" {
    for_each = aws_subnet.public
    subnet_id = each.value.id
    route_table_id = aws_route_table.public.id
}

# private route table
resource "aws_route_table" "db" {
    tags = {
        Name = "${local.project}-db-rt"
    }
    vpc_id = aws_vpc.main.id
}

# private route table asso
resource "aws_route_table_association" "db" {
    for_each = aws_subnet.db
    subnet_id = each.value.my_id
    route_table_id = aws_route_table.db.id
}