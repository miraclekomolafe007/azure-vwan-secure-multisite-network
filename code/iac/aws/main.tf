# AWS side of Lab 3, exported from the live build (eu-north-1) with
# Terraform import blocks and `terraform plan -generate-config-out`.
# The raw export was cleaned by hand: settings that conflict with each other
# or only repeat defaults were removed, IDs became references between
# resources, and private values became variables (variables.tf).
# Reference only: not applied to a new account. See ../README.md.

terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# ---------------------------------------------------------------- network

resource "aws_vpc" "lab3" {
  cidr_block           = "10.30.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = false
  instance_tenancy     = "default"

  tags = {
    Name = "vpc-lab3"
  }
}

resource "aws_subnet" "lab3" {
  vpc_id                  = aws_vpc.lab3.id
  cidr_block              = "10.30.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = false

  tags = {
    Name = "ecr-subnet"
  }
}

# ---------------------------------------------- site-to-site VPN to the hub

# Virtual private gateway: the AWS end of the tunnels (Amazon-side ASN 64512).
resource "aws_vpn_gateway" "lab3" {
  vpc_id          = aws_vpc.lab3.id
  amazon_side_asn = "64512"

  tags = {
    Name = "vgw-lab3"
  }
}

# Customer gateway: the Azure Virtual WAN hub VPN gateway (ASN 65515).
resource "aws_customer_gateway" "hub0" {
  bgp_asn    = "65515"
  ip_address = var.hub_vpn_gateway_public_ip
  type       = "ipsec.1"

  tags = {
    Name = "cgw-hub-0"
  }
}

# Dynamic (BGP) VPN with two tunnels. Inside addresses 169.254.21.0/30 and
# 169.254.22.0/30. IKEv2, AES256, SHA2-256, DH group 14.
resource "aws_vpn_connection" "lab3" {
  vpn_gateway_id      = aws_vpn_gateway.lab3.id
  customer_gateway_id = aws_customer_gateway.hub0.id
  type                = "ipsec.1"
  static_routes_only  = false

  tunnel1_inside_cidr                  = "169.254.21.0/30"
  tunnel1_ike_versions                 = ["ikev2"]
  tunnel1_phase1_dh_group_numbers      = [14]
  tunnel1_phase1_encryption_algorithms = ["AES256"]
  tunnel1_phase1_integrity_algorithms  = ["SHA2-256"]
  tunnel1_phase1_lifetime_seconds      = 28800
  tunnel1_phase2_dh_group_numbers      = [14]
  tunnel1_phase2_encryption_algorithms = ["AES256"]
  tunnel1_phase2_integrity_algorithms  = ["SHA2-256"]
  tunnel1_phase2_lifetime_seconds      = 3600
  tunnel1_dpd_timeout_action           = "clear"
  tunnel1_dpd_timeout_seconds          = 30
  tunnel1_rekey_fuzz_percentage        = 100
  tunnel1_rekey_margin_time_seconds    = 270
  tunnel1_replay_window_size           = 1024
  tunnel1_startup_action               = "add"
  tunnel1_preshared_key                = var.tunnel1_preshared_key

  tunnel2_inside_cidr                  = "169.254.22.0/30"
  tunnel2_ike_versions                 = ["ikev2"]
  tunnel2_phase1_dh_group_numbers      = [14]
  tunnel2_phase1_encryption_algorithms = ["AES256"]
  tunnel2_phase1_integrity_algorithms  = ["SHA2-256"]
  tunnel2_phase1_lifetime_seconds      = 28800
  tunnel2_phase2_dh_group_numbers      = [14]
  tunnel2_phase2_encryption_algorithms = ["AES256"]
  tunnel2_phase2_integrity_algorithms  = ["SHA2-256"]
  tunnel2_phase2_lifetime_seconds      = 3600
  tunnel2_dpd_timeout_action           = "clear"
  tunnel2_dpd_timeout_seconds          = 30
  tunnel2_rekey_fuzz_percentage        = 100
  tunnel2_rekey_margin_time_seconds    = 270
  tunnel2_replay_window_size           = 1024
  tunnel2_startup_action               = "add"
  tunnel2_preshared_key                = var.tunnel2_preshared_key

  tags = {
    Name = "vpn-lab3-1"
  }
}

# The VPC's main route table learns the Azure routes through the virtual
# private gateway (route propagation on). No static routes.
resource "aws_default_route_table" "main" {
  default_route_table_id = aws_vpc.lab3.default_route_table_id
  propagating_vgws       = [aws_vpn_gateway.lab3.id]
}

# ---------------------------------------------------------- server and rules

# Second layer in front of the server: only private (10.0.0.0/8) addresses
# and the admin's own IP can reach it, for ping and SSH.
resource "aws_security_group" "lab3" {
  name        = "sg_lab3"
  description = "Lab 3 server second layer"
  vpc_id      = aws_vpc.lab3.id

  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["10.0.0.0/8", "${var.admin_source_ip}/32"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8", "${var.admin_source_ip}/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "lab3" {
  ami                         = var.ami_id
  instance_type               = "c7i-flex.large"
  key_name                    = var.key_pair_name
  subnet_id                   = aws_subnet.lab3.id
  private_ip                  = "10.30.1.10"
  vpc_security_group_ids      = [aws_security_group.lab3.id]
  associate_public_ip_address = false
  ebs_optimized               = true
  monitoring                  = false
  source_dest_check           = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  root_block_device {
    volume_size           = 30
    volume_type           = "gp2"
    encrypted             = false
    delete_on_termination = true
  }
}
