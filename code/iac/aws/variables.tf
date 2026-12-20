variable "aws_region" {
  description = "AWS region of the lab."
  type        = string
  default     = "eu-north-1"
}

variable "hub_vpn_gateway_public_ip" {
  description = "Public IP of the Azure Virtual WAN hub VPN gateway (instance 0). Used by the customer gateway. Not stored in this repo."
  type        = string
}

variable "admin_source_ip" {
  description = "Your public IP, allowed to ping and SSH to the server (added as /32)."
  type        = string
}

variable "key_pair_name" {
  description = "Name of an existing EC2 key pair for the server."
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the server in this region."
  type        = string
}

variable "tunnel1_preshared_key" {
  description = "Pre-shared key for tunnel 1. Must match the key on the Azure hub connection. Not exported by AWS."
  type        = string
  sensitive   = true
}

variable "tunnel2_preshared_key" {
  description = "Pre-shared key for tunnel 2. Must match the key on the Azure hub connection. Not exported by AWS."
  type        = string
  sensitive   = true
}
