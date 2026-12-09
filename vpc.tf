resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name         = "fundamentals-vpc",
    CostCenter   = "27529",
    ContactEmail = "joelgrayiii@hotmail.com"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name         = "fundamentals-igw",
    CostCenter   = "27529",
    ContactEmail = "joelgrayiii@hotmail.com"
  }
}

# One NAT gateway for this lab, not a highly available production design.
resource "aws_eip" "nat" {
  #domain = "vpc"
  tags = { Name = "fundamentals-nat-eip" }
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.web_a.id
  depends_on    = [aws_internet_gateway.main]
  tags          = { Name = "fundamentals-nat" }
}