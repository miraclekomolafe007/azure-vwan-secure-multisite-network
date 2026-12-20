variable "subscription_id" {
  description = "Azure subscription ID that holds the lab (not stored in this repo)."
  type        = string
}

variable "admin_source_ip" {
  description = "Your public IP, allowed to SSH to the router (NSG rule SSH)."
  type        = string
}

variable "alert_email" {
  description = "Email for the VM auto-shutdown notifications."
  type        = string
}

variable "router_ssh_public_key" {
  description = "SSH public key for the router VM."
  type        = string
}

variable "router_admin_username" {
  description = "Admin user name of Router-VM."
  type        = string
}

variable "branch_admin_username" {
  description = "Admin user name of BRANCH-ENDPOINT."
  type        = string
}

variable "branch_admin_password" {
  description = "Admin password of BRANCH-ENDPOINT. Not exported by Azure."
  type        = string
  sensitive   = true
}

variable "linux_admin_username" {
  description = "Admin user name of LINUX-SERVER."
  type        = string
}

variable "linux_admin_password" {
  description = "Admin password of LINUX-SERVER. Not exported by Azure."
  type        = string
  sensitive   = true
}

variable "windows_admin_username" {
  description = "Admin user name of WINDOWS-SERVER."
  type        = string
}

variable "windows_admin_password" {
  description = "Admin password of WINDOWS-SERVER. Not exported by Azure."
  type        = string
  sensitive   = true
}
