terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.80.0"
    }
  }
}
provider "azurerm" {
  features {}
}
resource "azurerm_resource_group" "res-1" {
  location = "eastus"
  name     = "RG-LAB3-EDGE"
}
resource "azurerm_ssh_public_key" "res-1" {
  location            = "spaincentral"
  name                = "Router-VM-key"
  public_key          = var.router_ssh_public_key
  resource_group_name = azurerm_resource_group.res-1.name
}
resource "azurerm_linux_virtual_machine" "res-1" {
  admin_username                    = var.branch_admin_username
  admin_password = var.branch_admin_password
  allow_extension_operations        = true
  computer_name                     = "BRANCH-ENDPOINT"
  disk_controller_type              = "SCSI"
  location                          = "spaincentral"
  name                              = "BRANCH-ENDPOINT"
  network_interface_ids             = [azurerm_network_interface.res-1.id]
  patch_assessment_mode             = "ImageDefault"
  patch_mode                        = "ImageDefault"
  provision_vm_agent                = true
  resource_group_name               = azurerm_resource_group.res-1.name
  secure_boot_enabled               = true
  size                              = "Standard_D2_v4"
  vm_agent_platform_updates_enabled = true
  vtpm_enabled                      = true
  zone                              = "1"
  additional_capabilities {
  }
  boot_diagnostics {
  }
  os_disk {
    caching              = "ReadWrite"
    disk_size_gb         = 30
    storage_account_type = "StandardSSD_LRS"
  }
  source_image_reference {
    offer     = "ubuntu-24_04-lts"
    publisher = "canonical"
    sku       = "server"
    version   = "latest"
  }
}
resource "azurerm_linux_virtual_machine" "res-2" {
  admin_username                    = var.linux_admin_username
  admin_password = var.linux_admin_password
  allow_extension_operations        = true
  computer_name                     = "Linux-Server"
  disk_controller_type              = "NVMe"
  location                          = "eastus"
  name                              = "LINUX-SERVER"
  network_interface_ids             = [azurerm_network_interface.res-2.id]
  patch_assessment_mode             = "ImageDefault"
  patch_mode                        = "ImageDefault"
  provision_vm_agent                = true
  resource_group_name               = azurerm_resource_group.res-1.name
  secure_boot_enabled               = true
  size                              = "Standard_F1alds_v7"
  vm_agent_platform_updates_enabled = true
  vtpm_enabled                      = true
  zone                              = "1"
  additional_capabilities {
  }
  boot_diagnostics {
  }
  os_disk {
    caching              = "ReadWrite"
    disk_size_gb         = 30
    storage_account_type = "StandardSSD_LRS"
  }
  source_image_reference {
    offer     = "ubuntu-24_04-lts"
    publisher = "canonical"
    sku       = "server"
    version   = "latest"
  }
}
resource "azurerm_linux_virtual_machine" "res-3" {
  admin_username                    = var.router_admin_username
  allow_extension_operations        = true
  computer_name                     = "Router-VM"
  disable_password_authentication   = true
  disk_controller_type              = "SCSI"
  location                          = "spaincentral"
  name                              = "Router-VM"
  network_interface_ids             = [azurerm_network_interface.res-3.id]
  patch_assessment_mode             = "ImageDefault"
  patch_mode                        = "ImageDefault"
  provision_vm_agent                = true
  resource_group_name               = azurerm_resource_group.res-1.name
  secure_boot_enabled               = true
  size                              = "Standard_D2d_v4"
  vm_agent_platform_updates_enabled = true
  vtpm_enabled                      = true
  zone                              = "1"
  additional_capabilities {
  }
  admin_ssh_key {
    public_key = var.router_ssh_public_key
    username   = var.router_admin_username
  }
  boot_diagnostics {
  }
  os_disk {
    caching              = "ReadWrite"
    disk_size_gb         = 30
    storage_account_type = "StandardSSD_LRS"
  }
  source_image_reference {
    offer     = "ubuntu-24_04-lts"
    publisher = "canonical"
    sku       = "server"
    version   = "latest"
  }
}
resource "azurerm_virtual_machine_extension" "res-1" {
  auto_upgrade_minor_version = true
  name                       = "enablevmAccess"
  publisher                  = "Microsoft.OSTCExtensions"
  type                       = "VMAccessForLinux"
  type_handler_version       = "1.5"
  virtual_machine_id         = azurerm_linux_virtual_machine.res-3.id
}
resource "azurerm_windows_virtual_machine" "res-1" {
  admin_username                    = var.windows_admin_username
  admin_password = var.windows_admin_password
  allow_extension_operations        = true
  automatic_updates_enabled         = true
  computer_name                     = "Windows-Server"
  disk_controller_type              = "NVMe"
  enable_automatic_updates          = true
  location                          = "eastus"
  name                              = "WINDOWS-SERVER"
  network_interface_ids             = [azurerm_network_interface.res-4.id]
  patch_assessment_mode             = "ImageDefault"
  patch_mode                        = "AutomaticByOS"
  provision_vm_agent                = true
  resource_group_name               = azurerm_resource_group.res-1.name
  secure_boot_enabled               = true
  size                              = "Standard_F1alds_v7"
  vm_agent_platform_updates_enabled = true
  vtpm_enabled                      = true
  zone                              = "1"
  additional_capabilities {
  }
  boot_diagnostics {
  }
  os_disk {
    caching              = "ReadWrite"
    disk_size_gb         = 127
    storage_account_type = "StandardSSD_LRS"
  }
  source_image_reference {
    offer     = "WindowsServer"
    publisher = "MicrosoftWindowsServer"
    sku       = "2025-datacenter-g2"
    version   = "latest"
  }
}
resource "azurerm_dev_test_global_vm_shutdown_schedule" "res-1" {
  daily_recurrence_time = "0200"
  location              = "eastus"
  timezone              = "GMT Standard Time"
  virtual_machine_id    = azurerm_linux_virtual_machine.res-2.id
  notification_settings {
    email   = var.alert_email
    enabled = true
  }
}
resource "azurerm_dev_test_global_vm_shutdown_schedule" "res-2" {
  daily_recurrence_time = "0200"
  location              = "eastus"
  timezone              = "GMT Standard Time"
  virtual_machine_id    = azurerm_windows_virtual_machine.res-1.id
  notification_settings {
    email   = var.alert_email
    enabled = true
  }
}
resource "azurerm_ip_group" "res-1" {
  cidrs               = ["10.30.0.0/16"]
  location            = "eastus"
  name                = "ipg-aws"
  resource_group_name = azurerm_resource_group.res-1.name
}
resource "azurerm_ip_group" "res-2" {
  cidrs               = ["10.20.0.0/16"]
  location            = "eastus"
  name                = "ipg-branch"
  resource_group_name = azurerm_resource_group.res-1.name
}
resource "azurerm_ip_group" "res-3" {
  cidrs               = ["10.40.0.0/24"]
  location            = "eastus"
  name                = "ipg-hq"
  resource_group_name = azurerm_resource_group.res-1.name
}
resource "azurerm_ip_group" "res-4" {
  cidrs               = ["172.16.100.0/24"]
  location            = "eastus"
  name                = "ipg-p2s"
  resource_group_name = azurerm_resource_group.res-1.name
}
resource "azurerm_ip_group" "res-5" {
  cidrs               = ["10.11.0.0/16"]
  location            = "eastus"
  name                = "ipg-spoke"
  resource_group_name = azurerm_resource_group.res-1.name
}
resource "azurerm_ip_group" "res-6" {
  cidrs               = ["10.12.0.0/16"]
  location            = "eastus"
  name                = "ipg-spoke2"
  resource_group_name = azurerm_resource_group.res-1.name
}
resource "azurerm_network_interface" "res-1" {
  location            = "spaincentral"
  name                = "branch-endpoint781"
  resource_group_name = azurerm_resource_group.res-1.name
  ip_configuration {
    name                          = "ipconfig1"
    primary                       = true
    private_ip_address            = "10.20.1.4"
    private_ip_address_allocation = "Static"
    subnet_id                     = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/virtualNetworks/VNET-BRANCH/subnets/snet-lan"
  }
  depends_on = [
    # One of azurerm_subnet.res-1,azurerm_subnet_route_table_association.res-1 (can't auto-resolve as their ids are identical)
  ]
}
resource "azurerm_network_interface" "res-2" {
  accelerated_networking_enabled = true
  location                       = "eastus"
  name                           = "linux-server100"
  resource_group_name            = azurerm_resource_group.res-1.name
  ip_configuration {
    name                          = "ipconfig1"
    primary                       = true
    private_ip_address            = "10.11.1.4"
    private_ip_address_allocation = "Static"
    subnet_id                     = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/virtualNetworks/VNET-SPOKE1/subnets/snet-spoke1"
  }
  depends_on = [
    # One of azurerm_subnet.res-3,azurerm_subnet_network_security_group_association.res-1 (can't auto-resolve as their ids are identical)
  ]
}
resource "azurerm_network_interface" "res-3" {
  ip_forwarding_enabled = true
  location              = "spaincentral"
  name                  = "router-vm204"
  resource_group_name   = azurerm_resource_group.res-1.name
  ip_configuration {
    name                          = "ipconfig1"
    primary                       = true
    private_ip_address            = "10.20.0.4"
    private_ip_address_allocation = "Static"
    public_ip_address_id          = azurerm_public_ip.res-2.id
    subnet_id                     = azurerm_subnet.res-2.id
  }
}
resource "azurerm_network_interface_security_group_association" "res-1" {
  network_interface_id      = azurerm_network_interface.res-3.id
  network_security_group_id = azurerm_network_security_group.res-2.id
}
resource "azurerm_network_interface" "res-4" {
  accelerated_networking_enabled = true
  location                       = "eastus"
  name                           = "windows-server978"
  resource_group_name            = azurerm_resource_group.res-1.name
  ip_configuration {
    name                          = "ipconfig1"
    primary                       = true
    private_ip_address            = "10.12.1.4"
    private_ip_address_allocation = "Static"
    subnet_id                     = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/virtualNetworks/VNET-SPOKE2/subnets/snet-spoke2"
  }
  depends_on = [
    # One of azurerm_subnet.res-4,azurerm_subnet_network_security_group_association.res-2 (can't auto-resolve as their ids are identical)
  ]
}
resource "azurerm_network_security_group" "res-1" {
  location            = "eastus"
  name                = "Linux-Server-nsg"
  resource_group_name = azurerm_resource_group.res-1.name
}
resource "azurerm_network_security_group" "res-2" {
  location            = "spaincentral"
  name                = "Router-VM-nsg"
  resource_group_name = azurerm_resource_group.res-1.name
  security_rule = [{
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = ""
    destination_address_prefixes               = ["10.0.0.0/8", "172.16.100.0/24"]
    destination_application_security_group_ids = []
    destination_port_range                     = "*"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "allow-branch-lan-forward-to-lab"
    priority                                   = 200
    protocol                                   = "*"
    source_address_prefix                      = "10.20.1.0/24"
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
    }, {
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "*"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "22"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "SSH"
    priority                                   = 300
    protocol                                   = "Tcp"
    source_address_prefix                      = var.admin_source_ip
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
    }, {
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "10.20.1.0/24"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "*"
    destination_port_ranges                    = []
    direction                                  = "Outbound"
    name                                       = "allow-p2s-forward-to-branch-lan"
    priority                                   = 200
    protocol                                   = "*"
    source_address_prefix                      = "172.16.100.0/24"
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
    }, {
    access                                     = "Allow"
    description                                = "IKE and NAT-T from the hub VPN gateway"
    destination_address_prefix                 = "*"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = ""
    destination_port_ranges                    = ["4500", "500"]
    direction                                  = "Inbound"
    name                                       = "allow-ipsec-udp-500-4500"
    priority                                   = 310
    protocol                                   = "Udp"
    source_address_prefix                      = "*"
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
  }]
}
resource "azurerm_network_security_rule" "res-1" {
  access                      = "Allow"
  destination_address_prefix  = "*"
  destination_port_range      = "22"
  direction                   = "Inbound"
  name                        = "SSH"
  network_security_group_name = "Router-VM-nsg"
  priority                    = 300
  protocol                    = "Tcp"
  resource_group_name         = azurerm_resource_group.res-1.name
  source_address_prefix       = var.admin_source_ip
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-2,
  ]
}
resource "azurerm_network_security_rule" "res-2" {
  access                       = "Allow"
  destination_address_prefixes = ["10.0.0.0/8", "172.16.100.0/24"]
  destination_port_range       = "*"
  direction                    = "Inbound"
  name                         = "allow-branch-lan-forward-to-lab"
  network_security_group_name  = "Router-VM-nsg"
  priority                     = 200
  protocol                     = "*"
  resource_group_name          = azurerm_resource_group.res-1.name
  source_address_prefix        = "10.20.1.0/24"
  source_port_range            = "*"
  depends_on = [
    azurerm_network_security_group.res-2,
  ]
}
resource "azurerm_network_security_rule" "res-3" {
  access                      = "Allow"
  description                 = "IKE and NAT-T from the hub VPN gateway"
  destination_address_prefix  = "*"
  destination_port_ranges     = ["4500", "500"]
  direction                   = "Inbound"
  name                        = "allow-ipsec-udp-500-4500"
  network_security_group_name = "Router-VM-nsg"
  priority                    = 310
  protocol                    = "Udp"
  resource_group_name         = azurerm_resource_group.res-1.name
  source_address_prefix       = "*"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-2,
  ]
}
resource "azurerm_network_security_rule" "res-4" {
  access                      = "Allow"
  destination_address_prefix  = "10.20.1.0/24"
  destination_port_range      = "*"
  direction                   = "Outbound"
  name                        = "allow-p2s-forward-to-branch-lan"
  network_security_group_name = "Router-VM-nsg"
  priority                    = 200
  protocol                    = "*"
  resource_group_name         = azurerm_resource_group.res-1.name
  source_address_prefix       = "172.16.100.0/24"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-2,
  ]
}
resource "azurerm_network_security_group" "res-3" {
  location            = "eastus"
  name                = "nsg-spoke1"
  resource_group_name = azurerm_resource_group.res-1.name
  security_rule = [{
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "10.11.1.4"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "*"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "allow-icmp-hq-branch"
    priority                                   = 100
    protocol                                   = "Icmp"
    source_address_prefix                      = ""
    source_address_prefixes                    = ["10.20.0.0/16", "10.40.0.0/24"]
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
    }, {
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "10.11.1.4"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "22"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "allow-ssh-hq-branch"
    priority                                   = 110
    protocol                                   = "Tcp"
    source_address_prefix                      = ""
    source_address_prefixes                    = ["10.20.0.0/16", "10.40.0.0/24"]
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
    }, {
    access                                     = "Deny"
    description                                = ""
    destination_address_prefix                 = "*"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "*"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "deny-all-inbound"
    priority                                   = 4000
    protocol                                   = "*"
    source_address_prefix                      = "*"
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
  }]
}
resource "azurerm_network_security_rule" "res-5" {
  access                      = "Allow"
  destination_address_prefix  = "10.11.1.4"
  destination_port_range      = "*"
  direction                   = "Inbound"
  name                        = "allow-icmp-hq-branch"
  network_security_group_name = "nsg-spoke1"
  priority                    = 100
  protocol                    = "Icmp"
  resource_group_name         = azurerm_resource_group.res-1.name
  source_address_prefixes     = ["10.20.0.0/16", "10.40.0.0/24"]
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-3,
  ]
}
resource "azurerm_network_security_rule" "res-6" {
  access                      = "Allow"
  destination_address_prefix  = "10.11.1.4"
  destination_port_range      = "22"
  direction                   = "Inbound"
  name                        = "allow-ssh-hq-branch"
  network_security_group_name = "nsg-spoke1"
  priority                    = 110
  protocol                    = "Tcp"
  resource_group_name         = azurerm_resource_group.res-1.name
  source_address_prefixes     = ["10.20.0.0/16", "10.40.0.0/24"]
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-3,
  ]
}
resource "azurerm_network_security_rule" "res-7" {
  access                      = "Deny"
  destination_address_prefix  = "*"
  destination_port_range      = "*"
  direction                   = "Inbound"
  name                        = "deny-all-inbound"
  network_security_group_name = "nsg-spoke1"
  priority                    = 4000
  protocol                    = "*"
  resource_group_name         = azurerm_resource_group.res-1.name
  source_address_prefix       = "*"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-3,
  ]
}
resource "azurerm_network_security_group" "res-4" {
  location            = "eastus"
  name                = "nsg-spoke2"
  resource_group_name = azurerm_resource_group.res-1.name
  security_rule = [{
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "10.12.1.4"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = ""
    destination_port_ranges                    = ["443", "80"]
    direction                                  = "Inbound"
    name                                       = "allow-web-sites-p2s"
    priority                                   = 110
    protocol                                   = "Tcp"
    source_address_prefix                      = ""
    source_address_prefixes                    = ["10.20.0.0/16", "10.40.0.0/24", "172.16.100.0/24"]
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
    }, {
    access                                     = "Allow"
    description                                = ""
    destination_address_prefix                 = "10.12.1.4"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "*"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "allow-icmp-sites-p2s"
    priority                                   = 100
    protocol                                   = "Icmp"
    source_address_prefix                      = ""
    source_address_prefixes                    = ["10.20.0.0/16", "10.40.0.0/24", "172.16.100.0/24"]
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
    }, {
    access                                     = "Deny"
    description                                = ""
    destination_address_prefix                 = "*"
    destination_address_prefixes               = []
    destination_application_security_group_ids = []
    destination_port_range                     = "*"
    destination_port_ranges                    = []
    direction                                  = "Inbound"
    name                                       = "deny-all-inbound"
    priority                                   = 4000
    protocol                                   = "*"
    source_address_prefix                      = "*"
    source_address_prefixes                    = []
    source_application_security_group_ids      = []
    source_port_range                          = "*"
    source_port_ranges                         = []
  }]
}
resource "azurerm_network_security_rule" "res-8" {
  access                      = "Allow"
  destination_address_prefix  = "10.12.1.4"
  destination_port_range      = "*"
  direction                   = "Inbound"
  name                        = "allow-icmp-sites-p2s"
  network_security_group_name = "nsg-spoke2"
  priority                    = 100
  protocol                    = "Icmp"
  resource_group_name         = azurerm_resource_group.res-1.name
  source_address_prefixes     = ["10.20.0.0/16", "10.40.0.0/24", "172.16.100.0/24"]
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-4,
  ]
}
resource "azurerm_network_security_rule" "res-9" {
  access                      = "Allow"
  destination_address_prefix  = "10.12.1.4"
  destination_port_ranges     = ["443", "80"]
  direction                   = "Inbound"
  name                        = "allow-web-sites-p2s"
  network_security_group_name = "nsg-spoke2"
  priority                    = 110
  protocol                    = "Tcp"
  resource_group_name         = azurerm_resource_group.res-1.name
  source_address_prefixes     = ["10.20.0.0/16", "10.40.0.0/24", "172.16.100.0/24"]
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-4,
  ]
}
resource "azurerm_network_security_rule" "res-10" {
  access                      = "Deny"
  destination_address_prefix  = "*"
  destination_port_range      = "*"
  direction                   = "Inbound"
  name                        = "deny-all-inbound"
  network_security_group_name = "nsg-spoke2"
  priority                    = 4000
  protocol                    = "*"
  resource_group_name         = azurerm_resource_group.res-1.name
  source_address_prefix       = "*"
  source_port_range           = "*"
  depends_on = [
    azurerm_network_security_group.res-4,
  ]
}
resource "azurerm_public_ip" "res-1" {
  allocation_method   = "Static"
  location            = "spaincentral"
  name                = "BRANCH-ENDPOINT-ip"
  resource_group_name = azurerm_resource_group.res-1.name
  zones               = ["1"]
}
resource "azurerm_public_ip" "res-2" {
  allocation_method   = "Static"
  location            = "spaincentral"
  name                = "Router-VM-ip"
  resource_group_name = azurerm_resource_group.res-1.name
  zones               = ["1"]
}
resource "azurerm_public_ip" "res-3" {
  allocation_method   = "Static"
  location            = "eastus"
  name                = "Windows-Server-ip"
  resource_group_name = azurerm_resource_group.res-1.name
  zones               = ["1"]
}
resource "azurerm_virtual_network" "res-1" {
  address_space       = ["10.20.0.0/16"]
  location            = "spaincentral"
  name                = "VNET-BRANCH"
  resource_group_name = azurerm_resource_group.res-1.name
  subnet = [{
    address_prefixes                              = ["10.20.0.0/24"]
    default_outbound_access_enabled               = false
    delegation                                    = []
    id                                            = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/virtualNetworks/VNET-BRANCH/subnets/snet-router"
    name                                          = "snet-router"
    private_endpoint_network_policies             = "Disabled"
    private_link_service_network_policies_enabled = true
    route_table_id                                = ""
    security_group                                = ""
    service_endpoint_policy_ids                   = []
    service_endpoints                             = []
    }, {
    address_prefixes                              = ["10.20.1.0/24"]
    default_outbound_access_enabled               = false
    delegation                                    = []
    id                                            = azurerm_subnet_route_table_association.res-1.id
    name                                          = "snet-lan"
    private_endpoint_network_policies             = "Disabled"
    private_link_service_network_policies_enabled = true
    route_table_id                                = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/routeTables/rt-branch-lan"
    security_group                                = ""
    service_endpoint_policy_ids                   = []
    service_endpoints                             = []
  }]
}
resource "azurerm_subnet" "res-1" {
  address_prefixes                = ["10.20.1.0/24"]
  default_outbound_access_enabled = false
  name                            = "snet-lan"
  resource_group_name             = azurerm_resource_group.res-1.name
  virtual_network_name            = "VNET-BRANCH"
  depends_on = [
    azurerm_virtual_network.res-1,
  ]
}
resource "azurerm_subnet_route_table_association" "res-1" {
  route_table_id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/routeTables/rt-branch-lan"
  subnet_id      = azurerm_subnet.res-1.id
}
resource "azurerm_subnet" "res-2" {
  address_prefixes                = ["10.20.0.0/24"]
  default_outbound_access_enabled = false
  name                            = "snet-router"
  resource_group_name             = azurerm_resource_group.res-1.name
  virtual_network_name            = "VNET-BRANCH"
  depends_on = [
    azurerm_virtual_network.res-1,
  ]
}
resource "azurerm_virtual_network" "res-2" {
  address_space       = ["10.11.0.0/16"]
  location            = "eastus"
  name                = "VNET-SPOKE1"
  resource_group_name = azurerm_resource_group.res-1.name
  subnet = [{
    address_prefixes                              = ["10.11.1.0/24"]
    default_outbound_access_enabled               = false
    delegation                                    = []
    id                                            = azurerm_subnet_network_security_group_association.res-1.id
    name                                          = "snet-spoke1"
    private_endpoint_network_policies             = "Disabled"
    private_link_service_network_policies_enabled = true
    route_table_id                                = ""
    security_group                                = azurerm_network_security_group.res-3.id
    service_endpoint_policy_ids                   = []
    service_endpoints                             = []
  }]
}
resource "azurerm_subnet" "res-3" {
  address_prefixes                = ["10.11.1.0/24"]
  default_outbound_access_enabled = false
  name                            = "snet-spoke1"
  resource_group_name             = azurerm_resource_group.res-1.name
  virtual_network_name            = "VNET-SPOKE1"
  depends_on = [
    azurerm_virtual_network.res-2,
  ]
}
resource "azurerm_subnet_network_security_group_association" "res-1" {
  network_security_group_id = azurerm_network_security_group.res-3.id
  subnet_id                 = azurerm_subnet.res-3.id
}
resource "azurerm_virtual_network" "res-3" {
  address_space       = ["10.12.0.0/16"]
  location            = "eastus"
  name                = "VNET-SPOKE2"
  resource_group_name = azurerm_resource_group.res-1.name
  subnet = [{
    address_prefixes                              = ["10.12.1.0/24"]
    default_outbound_access_enabled               = false
    delegation                                    = []
    id                                            = azurerm_subnet_network_security_group_association.res-2.id
    name                                          = "snet-spoke2"
    private_endpoint_network_policies             = "Disabled"
    private_link_service_network_policies_enabled = true
    route_table_id                                = ""
    security_group                                = azurerm_network_security_group.res-4.id
    service_endpoint_policy_ids                   = []
    service_endpoints                             = []
  }]
}
resource "azurerm_subnet" "res-4" {
  address_prefixes                = ["10.12.1.0/24"]
  default_outbound_access_enabled = false
  name                            = "snet-spoke2"
  resource_group_name             = azurerm_resource_group.res-1.name
  virtual_network_name            = "VNET-SPOKE2"
  depends_on = [
    azurerm_virtual_network.res-3,
  ]
}
resource "azurerm_subnet_network_security_group_association" "res-2" {
  network_security_group_id = azurerm_network_security_group.res-4.id
  subnet_id                 = azurerm_subnet.res-4.id
}
resource "azurerm_log_analytics_workspace" "res-1" {
  location            = "eastus"
  name                = "LAW-LAB-3"
  resource_group_name = azurerm_resource_group.res-1.name
  retention_in_days   = 30
  sku                 = "PerGB2018"
}
