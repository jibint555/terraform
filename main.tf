#vpc creation block
resource "aws_vpc" "myvpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name = "${var.project_name}-${var.project_env}"
  }
}
#internet gateway creation block

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.myvpc.id
  tags = {
    Name = "${var.project_name}-${var.project_env}"
  }
}
#subnet creation

resource "aws_subnet" "public_subnets" {
  count                   = var.subnet_count
  vpc_id                  = aws_vpc.myvpc.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 3, "${count.index}")
  availability_zone       = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]
  map_public_ip_on_launch = true
  tags = {
    Name = "${var.project_name}-${var.project_env}-public_subnet${count.index + 1}"
  }
}
resource "aws_subnet" "private_subnet" {
  count                   = var.subnet_count
  vpc_id                  = aws_vpc.myvpc.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 3, "${count.index + var.subnet_count}")
  availability_zone       = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]
  map_public_ip_on_launch = false
  tags = {
    Name = "${var.project_name}-${var.project_env}-private_subnet${count.index + 1}"
  }
}

resource "aws_eip" "eip_natgw" {
  domain = "vpc"
  tags = {
    Name = "${var.project_name}-${var.project_env}-nat_eip"
  }
}
resource "aws_nat_gateway" "natgw" {
  allocation_id = aws_eip.eip_natgw.id
  subnet_id     = aws_subnet.public_subnets[1].id
  tags = {
    Name = "${var.project_name}-${var.project_env}-natgw"
  }
  depends_on = [aws_internet_gateway.igw]
}


resource "aws_route_table" "public_rtbl" {
  vpc_id = aws_vpc.myvpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = {
    Name = "${var.project_name}-${var.project_env}-public_rtbl"
  }
}
resource "aws_route_table" "private_rtbl" {
  vpc_id = aws_vpc.myvpc.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.natgw.id
  }
  tags = {
    Name = "${var.project_name}-${var.project_env}-private_rtbl"
  }
}

resource "aws_route_table_association" "public" {
  count          = var.subnet_count
  subnet_id      = aws_subnet.public_subnets["${count.index}"].id
  route_table_id = aws_route_table.public_rtbl.id
}

resource "aws_route_table_association" "private" {
  count          = var.subnet_count
  subnet_id      = aws_subnet.private_subnet["${count.index}"].id
  route_table_id = aws_route_table.private_rtbl.id
}



#resource "aws_instance" "my_first_instance" {
#   ami = "ami-0f918f7e67a3323f0"
#   instance_type="t2.micro"
   
