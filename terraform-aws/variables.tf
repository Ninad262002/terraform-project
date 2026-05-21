variable vpc_cidr {
  type        = string
  default     = "10.0.0.0/16"
  description = "CIDR block for VPC"
}

variable vpc_name {
  type        = string
  default     = "custom-vpc"
  description = "Name of VPC"
}


variable subnet_name {
  type        = string
  default     = "public-subnet"
  description = "Name of subnet"
}

variable "subnet" {
  type=map(object({
    cidr_block=string
    public=bool
  }))
}

variable ig_name {
  type        = string
  default     = "ig"
  description = "Name of internet gateway "
}

variable rt_name {
  type        = string
  default     = "routing-table"
  description = "Name of routing table "
}

variable rt_cidr {
  type        = string
  default     = "0.0.0.0/0"
  description = "CIDR Block for rt"
}


variable "ami" {
  default = "ami-091138d0f0d41ff90"
}

variable "instance_type" {
  default = "t2.micro"
}

variable ec2_name {
  type        = string
  default     = "Terraform project"
  description = "Name of ec2 "
}

variable sg_name {
    type = string
    default = "allow_tls"
    description = "Name of sg"
}


variable ingress_ports {
    type = list(number)
}

variable bucketname {
    type = string
    default = "myninad-bucket-2026-dev"
}


