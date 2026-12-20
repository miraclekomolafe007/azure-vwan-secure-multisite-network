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
  name     = "RG-LAB3-HUB"
}
resource "azurerm_firewall" "res-1" {
  firewall_policy_id  = azurerm_firewall_policy.res-1.id
  location            = "eastus"
  name                = "AzureFirewall_hub-lab3"
  resource_group_name = azurerm_resource_group.res-1.name
  sku_name            = "AZFW_Hub"
  sku_tier            = "Standard"
  virtual_hub {
    virtual_hub_id = azurerm_virtual_hub.res-1.id
  }
}
resource "azurerm_firewall_policy" "res-1" {
  location            = "eastus"
  name                = "rcg-lab3-network"
  resource_group_name = azurerm_resource_group.res-1.name
  threat_intelligence_allowlist {
  }
}
resource "azurerm_firewall_policy_rule_collection_group" "res-1" {
  firewall_policy_id = azurerm_firewall_policy.res-1.id
  name               = "DefaultNetworkRuleCollectionGroup"
  priority           = 200
  network_rule_collection {
    action   = "Deny"
    name     = "rc-deny"
    priority = 100
    rule {
      destination_ip_groups = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-spoke"]
      destination_ports     = ["*"]
      name                  = "deny-p2s-spoke1"
      protocols             = ["Any"]
      source_ip_groups      = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-p2s"]
    }
    rule {
      destination_ip_groups = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-aws"]
      destination_ports     = ["*"]
      name                  = "deny-p2s-aws"
      protocols             = ["Any"]
      source_ip_groups      = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-p2s"]
    }
  }
  network_rule_collection {
    action   = "Allow"
    name     = "rc-allow"
    priority = 200
    rule {
      destination_ip_groups = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-hq", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-spoke", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-spoke2", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-aws"]
      destination_ports     = ["22", "80", "443"]
      name                  = "allow-branch-to-all"
      protocols             = ["TCP", "ICMP"]
      source_ip_groups      = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-branch"]
    }
    rule {
      destination_addresses = ["10.12.1.4"]
      destination_ports     = ["22", "80", "443"]
      name                  = "allow-p2s-app"
      protocols             = ["ICMP", "TCP"]
      source_ip_groups      = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-p2s"]
    }
    rule {
      destination_ip_groups = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-hq", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-branch"]
      destination_ports     = ["22", "80", "443"]
      name                  = "allow-p2s-sites"
      protocols             = ["TCP", "ICMP"]
      source_ip_groups      = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-p2s"]
    }
    rule {
      destination_ip_groups = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-branch", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-spoke", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-spoke2", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-aws"]
      destination_ports     = ["22", "80", "443"]
      name                  = "allow-hq-to-all"
      protocols             = ["TCP", "ICMP"]
      source_ip_groups      = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-hq"]
    }
  }
}
resource "azurerm_point_to_site_vpn_gateway" "res-1" {
  location                    = "eastus"
  name                        = "${var.p2s_gateway_guid}-eastus-p2s-gw"
  resource_group_name         = azurerm_resource_group.res-1.name
  scale_unit                  = 1
  virtual_hub_id              = azurerm_virtual_hub.res-1.id
  vpn_server_configuration_id = azurerm_vpn_server_configuration.res-1.id
  connection_configuration {
    internet_security_enabled = true
    name                      = "P2SConnectionConfigDefault"
    route {
      associated_route_table_id = azurerm_virtual_hub_route_table.res-1.id
      propagated_route_table {
        ids    = [azurerm_virtual_hub_route_table.res-2.id]
        labels = ["none"]
      }
    }
    vpn_client_address_pool {
      address_prefixes = ["172.16.100.0/24"]
    }
  }
}
resource "azurerm_route_table" "res-1" {
  location            = "spaincentral"
  name                = "rt-branch-lan"
  resource_group_name = azurerm_resource_group.res-1.name
  route = [{
    address_prefix         = "10.0.0.0/8"
    name                   = "to-lab-10-8-via-router"
    next_hop_in_ip_address = "10.20.0.4"
    next_hop_type          = "VirtualAppliance"
    }, {
    address_prefix         = "172.16.100.0/24"
    name                   = "to-p2s-via-router"
    next_hop_in_ip_address = "10.20.0.4"
    next_hop_type          = "VirtualAppliance"
  }]
}
resource "azurerm_route" "res-1" {
  address_prefix         = "10.0.0.0/8"
  name                   = "to-lab-10-8-via-router"
  next_hop_in_ip_address = "10.20.0.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = azurerm_resource_group.res-1.name
  route_table_name       = "rt-branch-lan"
  depends_on = [
    azurerm_route_table.res-1,
  ]
}
resource "azurerm_route" "res-2" {
  address_prefix         = "172.16.100.0/24"
  name                   = "to-p2s-via-router"
  next_hop_in_ip_address = "10.20.0.4"
  next_hop_type          = "VirtualAppliance"
  resource_group_name    = azurerm_resource_group.res-1.name
  route_table_name       = "rt-branch-lan"
  depends_on = [
    azurerm_route_table.res-1,
  ]
}
resource "azurerm_virtual_hub" "res-1" {
  address_prefix      = "10.10.0.0/22"
  location            = "eastus"
  name                = "hub-lab3"
  resource_group_name = azurerm_resource_group.res-1.name
  sku                 = "Standard"
  virtual_wan_id      = azurerm_virtual_wan.res-1.id
}
resource "azurerm_virtual_hub_route_table" "res-1" {
  labels         = ["default"]
  name           = "defaultRouteTable"
  virtual_hub_id = azurerm_virtual_hub.res-1.id
  route {
    destinations      = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
    destinations_type = "CIDR"
    name              = "_policy_PrivateTraffic"
    next_hop          = azurerm_firewall.res-1.id
  }
}
resource "azurerm_virtual_hub_route_table" "res-2" {
  labels         = ["none"]
  name           = "noneRouteTable"
  virtual_hub_id = azurerm_virtual_hub.res-1.id
}
resource "azurerm_virtual_hub_connection" "res-1" {
  internet_security_enabled = true
  name                      = "conn-spoke1"
  remote_virtual_network_id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/virtualNetworks/VNET-SPOKE1"
  virtual_hub_id            = azurerm_virtual_hub.res-1.id
  routing {
    associated_route_table_id = azurerm_virtual_hub_route_table.res-1.id
    propagated_route_table {
      labels          = ["none"]
      route_table_ids = [azurerm_virtual_hub_route_table.res-2.id]
    }
  }
}
resource "azurerm_virtual_hub_connection" "res-2" {
  internet_security_enabled = true
  name                      = "conn-spoke2"
  remote_virtual_network_id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/virtualNetworks/VNET-SPOKE2"
  virtual_hub_id            = azurerm_virtual_hub.res-1.id
  routing {
    associated_route_table_id = azurerm_virtual_hub_route_table.res-1.id
    propagated_route_table {
      labels          = ["none"]
      route_table_ids = [azurerm_virtual_hub_route_table.res-2.id]
    }
  }
}
resource "azurerm_virtual_hub_routing_intent" "res-1" {
  name           = "hubRoutingIntent"
  virtual_hub_id = azurerm_virtual_hub.res-1.id
  routing_policy {
    destinations = ["PrivateTraffic"]
    name         = "PrivateTraffic"
    next_hop     = azurerm_firewall.res-1.id
  }
}
resource "azurerm_virtual_wan" "res-1" {
  location            = "eastus"
  name                = "vwan-lab3"
  resource_group_name = azurerm_resource_group.res-1.name
}
resource "azurerm_vpn_gateway" "res-1" {
  location            = "eastus"
  name                = "${var.vpn_gateway_guid}-eastus-gw"
  resource_group_name = azurerm_resource_group.res-1.name
  virtual_hub_id      = azurerm_virtual_hub.res-1.id
  bgp_settings {
    asn         = 65515
    peer_weight = 0
    instance_0_bgp_peering_address {
      custom_ips = ["169.254.21.2", "169.254.22.2"]
    }
    instance_1_bgp_peering_address {
      custom_ips = ["169.254.21.6", "169.254.21.7"]
    }
  }
}
resource "azurerm_vpn_gateway_connection" "res-1" {
  name               = "Connection-site-aws"
  remote_vpn_site_id = azurerm_vpn_site.res-1.id
  vpn_gateway_id     = azurerm_vpn_gateway.res-1.id
  routing {
    associated_route_table = azurerm_virtual_hub_route_table.res-1.id
    propagated_route_table {
      labels          = ["none"]
      route_table_ids = [azurerm_virtual_hub_route_table.res-2.id]
    }
  }
  vpn_link {
    bgp_enabled      = true
    name             = "link-aws-t1"
    vpn_site_link_id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnSites/site-aws/vpnSiteLinks/link-aws-t1"
    ipsec_policy {
      dh_group                 = "DHGroup14"
      encryption_algorithm     = "AES256"
      ike_encryption_algorithm = "AES256"
      ike_integrity_algorithm  = "SHA256"
      integrity_algorithm      = "SHA256"
      pfs_group                = "PFS14"
      sa_data_size_kb          = 0
      sa_lifetime_sec          = 3600
    }
  }
  vpn_link {
    bgp_enabled      = true
    name             = "link-aws-t2"
    vpn_site_link_id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnSites/site-aws/vpnSiteLinks/link-aws-t2"
    ipsec_policy {
      dh_group                 = "DHGroup14"
      encryption_algorithm     = "AES256"
      ike_encryption_algorithm = "AES256"
      ike_integrity_algorithm  = "SHA256"
      integrity_algorithm      = "SHA256"
      pfs_group                = "PFS14"
      sa_data_size_kb          = 0
      sa_lifetime_sec          = 3600
    }
  }
}
resource "azurerm_vpn_gateway_connection" "res-2" {
  name               = "Connection-site-branch"
  remote_vpn_site_id = azurerm_vpn_site.res-2.id
  vpn_gateway_id     = azurerm_vpn_gateway.res-1.id
  routing {
    associated_route_table = azurerm_virtual_hub_route_table.res-1.id
    propagated_route_table {
      labels          = ["none"]
      route_table_ids = [azurerm_virtual_hub_route_table.res-2.id]
    }
  }
  vpn_link {
    bgp_enabled         = true
    dpd_timeout_seconds = 45
    name                = "link-branch"
    vpn_site_link_id    = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnSites/site-branch/vpnSiteLinks/link-branch"
    ipsec_policy {
      dh_group                 = "DHGroup14"
      encryption_algorithm     = "AES256"
      ike_encryption_algorithm = "AES256"
      ike_integrity_algorithm  = "SHA256"
      integrity_algorithm      = "SHA256"
      pfs_group                = "PFS14"
      sa_data_size_kb          = 0
      sa_lifetime_sec          = 27000
    }
  }
}
resource "azurerm_vpn_server_configuration" "res-1" {
  location                 = "eastus"
  name                     = "uvpn-lab3"
  resource_group_name      = azurerm_resource_group.res-1.name
  vpn_authentication_types = ["AAD"]
  vpn_protocols            = ["OpenVPN"]
  azure_active_directory_authentication {
    audience = "c632b3df-fb67-4d84-bdcf-b95ad541b5c8"
    issuer   = "https://sts.windows.net/${var.tenant_id}/"
    tenant   = "https://login.microsoftonline.com/${var.tenant_id}"
  }
  radius {
  }
}
resource "azurerm_vpn_site" "res-1" {
  device_vendor       = "others"
  location            = "swedencentral"
  name                = "site-aws"
  resource_group_name = azurerm_resource_group.res-1.name
  virtual_wan_id      = azurerm_virtual_wan.res-1.id
  link {
    ip_address    = var.aws_tunnel1_ip
    name          = "link-aws-t1"
    provider_name = "AWS"
    speed_in_mbps = 100
    bgp {
      asn             = 64512
      peering_address = "169.254.21.1"
    }
  }
  link {
    ip_address    = var.aws_tunnel2_ip
    name          = "link-aws-t2"
    provider_name = "AWS"
    speed_in_mbps = 100
    bgp {
      asn             = 64512
      peering_address = "169.254.22.1"
    }
  }
  o365_policy {
    traffic_category {
    }
  }
}
resource "azurerm_vpn_site" "res-2" {
  device_vendor       = "Other"
  location            = "spaincentral"
  name                = "site-branch"
  resource_group_name = azurerm_resource_group.res-1.name
  virtual_wan_id      = azurerm_virtual_wan.res-1.id
  link {
    ip_address    = var.branch_public_ip
    name          = "link-branch"
    provider_name = "branch-isp"
    speed_in_mbps = 100
    bgp {
      asn             = 65020
      peering_address = "10.20.255.1"
    }
  }
  o365_policy {
    traffic_category {
    }
  }
}
