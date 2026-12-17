variable "cidr" {
  type = string
  validation {
    condition     = can(cidrsubnet(var.cidr, 4, 3)) && can(regex("^10[.][0-9]+[.]0[.]0/16$", var.cidr))
    error_message = "Supply an aligned 10.x.0.0/16 IPv4 network."
  }
}
data "aws_availability_zones" "available" {
  state = "available"
}
resource "aws_vpc" "this" {
  cidr_block           = var.cidr
  enable_dns_hostnames = true
}
resource "aws_subnet" "tier" {
  count                   = 4
  vpc_id                  = aws_vpc.this.id
  availability_zone       = data.aws_availability_zones.available.names[count.index % 2]
  cidr_block              = cidrsubnet(var.cidr, 4, count.index)
  map_public_ip_on_launch = false
}
resource "aws_internet_gateway" "edge" {
  vpc_id = aws_vpc.this.id
}
resource "aws_route_table" "edge" {
  vpc_id = aws_vpc.this.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.edge.id
  }
}
resource "aws_route_table_association" "public" {
  count          = 2
  subnet_id      = aws_subnet.tier[count.index].id
  route_table_id = aws_route_table.edge.id
}
resource "aws_security_group" "web" {
  vpc_id      = aws_vpc.this.id
  description = "No SSH. Optional HTTPS from approved client only."
}
variable "client" {
  type    = string
  default = null
  validation {
    condition     = var.client == null ? true : can(cidrnetmask(var.client)) && endswith(var.client, "/32")
    error_message = "Only an individual IPv4 client is accepted."
  }
}
resource "aws_vpc_security_group_ingress_rule" "https" {
  count             = var.client == null ? 0 : 1
  security_group_id = aws_security_group.web.id
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = var.client
}
resource "aws_security_group" "db" {
  vpc_id = aws_vpc.this.id
}
resource "aws_vpc_security_group_ingress_rule" "mysql" {
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.web.id
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
}
resource "aws_vpc_security_group_egress_rule" "mysql" {
  security_group_id            = aws_security_group.web.id
  referenced_security_group_id = aws_security_group.db.id
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
}
output "private_subnets" {
  value = slice(aws_subnet.tier[*].id, 2, 4)
}
output "public_subnet" {
  value = aws_subnet.tier[0].id
}
output "database_group" {
  value = aws_security_group.db.id
}
output "web_group" {
  value = aws_security_group.web.id
}
