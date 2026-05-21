resource "aws_vpc" "custom_vpc" {
  cidr_block       = var.vpc_cidr
  #instance_tenancy = "default"

  tags = {
    Name = var.vpc_name
  }
}

output vpc-name {
  value       = aws_vpc.custom_vpc.tags["Name"]
  description = ""
}


resource "aws_subnet" "subnet" {
  for_each = var.subnet
  vpc_id     = aws_vpc.custom_vpc.id
  cidr_block = each.value.cidr_block
  map_public_ip_on_launch = each.value.public
  tags = {
    Name = each.key
  }
}

output "public-subnet-name" {
  value = aws_subnet.subnet["public_subnet"].tags["Name"]
  description=""
}

output "private-subnet-name" {
  value = aws_subnet.subnet["private_subnet"].tags["Name"]
  description=""
}


resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.custom_vpc.id 

  tags = {
    Name = var.ig_name
  }
}

output ig-name {
  value       = var.ig_name
  description = ""
}


resource "aws_route_table" "example" {
  vpc_id = aws_vpc.custom_vpc.id 

  route {
    cidr_block = var.rt_cidr
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name = var.rt_name
  }
}

output rt-name {
  value       = var.rt_name
  description = ""
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.subnet["public_subnet"].id
  route_table_id = aws_route_table.example.id
}

resource "aws_instance" "example" {
  ami           = var.ami
  instance_type = var.instance_type
  subnet_id = aws_subnet.subnet["public_subnet"].id
  
  tags = {
    Name = var.ec2_name
  }
}

output ec2-name {
  value       = var.ec2_name
  description = ""
}

resource "aws_security_group" "allow_tls" {
  name        = var.sg_name
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.custom_vpc.id

  tags = {
    Name = var.sg_name
  }
}


resource "aws_vpc_security_group_ingress_rule" "allow_ports" {
  for_each = { for port in var.ingress_ports : port => port }

  security_group_id = aws_security_group.allow_tls.id
  cidr_ipv4         = aws_vpc.custom_vpc.cidr_block
  from_port         = each.value
  to_port           = each.value
  ip_protocol       = "tcp"
}

resource "aws_s3_bucket" "example" {
  bucket = var.bucketname
}

output s3-name {
  value       = var.bucketname
  description = ""
}

resource "aws_s3_bucket_versioning" "versioning_example" {
  bucket = aws_s3_bucket.example.id
  versioning_configuration {
    status = "Enabled"
  }
}

terraform {
  backend "s3" {
  bucket         = "mys3-bucket-tfstate"   # your exact bucket name
  key            = "dev/terraform.tfstate"
  region         = "us-east-1"
  dynamodb_table = "terraform-state-lock"
  encrypt        = true
}
}



