variable "subscription_id" {
  description = "Azure subscription ID that holds the lab (not stored in this repo)."
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID used for remote-user sign-in (not stored in this repo)."
  type        = string
}

variable "p2s_gateway_guid" {
  description = "GUID Azure puts in front of the point-to-site gateway name (<guid>-eastus-p2s-gw)."
  type        = string
}

variable "vpn_gateway_guid" {
  description = "GUID Azure puts in front of the site-to-site gateway name (<guid>-eastus-gw)."
  type        = string
}

variable "branch_public_ip" {
  description = "Public IP of the branch router (VPN site link site-branch)."
  type        = string
}

variable "aws_tunnel1_ip" {
  description = "Public IP of AWS VPN tunnel 1 (VPN site link link-aws-t1)."
  type        = string
}

variable "aws_tunnel2_ip" {
  description = "Public IP of AWS VPN tunnel 2 (VPN site link link-aws-t2)."
  type        = string
}
