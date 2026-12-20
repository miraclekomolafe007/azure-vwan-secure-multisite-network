terraform {
  required_providers {
    azapi = {
      source  = "Azure/azapi"
      version = "2.10.0"
    }
  }
}
provider "azapi" {}
resource "azapi_resource" "res-1" {
  body = {
    properties = {}
  }
  location  = "eastus"
  name      = "RG-LAB3-HUB"
  parent_id = "/subscriptions/${var.subscription_id}"
  type      = "Microsoft.Resources/resourceGroups@2025-04-01"
}
resource "azapi_resource" "res-2" {
  body = {
    properties = {
      additionalProperties = {}
      firewallPolicy = {
        id = "/subscriptions/${var.subscription_id}/resourcegroups/RG-LAB3-HUB/providers/Microsoft.Network/firewallPolicies/rcg-lab3-network"
      }
      hubIPAddresses = {
        privateIPAddress = "10.10.1.4"
        publicIPs = {
          count = 1
        }
      }
      sku = {
        name = "AZFW_Hub"
        tier = "Standard"
      }
      virtualHub = {
        id = azapi_resource.res-9.id
      }
    }
  }
  location  = "eastus"
  name      = "AzureFirewall_hub-lab3"
  parent_id = azapi_resource.res-1.id
  type      = "Microsoft.Network/azureFirewalls@2025-05-01"
}
resource "azapi_resource" "res-3" {
  body = {
    properties = {
      sku = {
        tier = "Standard"
      }
      threatIntelMode = "Alert"
      threatIntelWhitelist = {
        fqdns       = []
        ipAddresses = []
      }
    }
  }
  location  = "eastus"
  name      = "rcg-lab3-network"
  parent_id = azapi_resource.res-1.id
  type      = "Microsoft.Network/firewallPolicies@2025-05-01"
}
resource "azapi_resource" "res-4" {
  body = {
    properties = {
      priority = 200
      ruleCollections = [{
        action = {
          type = "Deny"
        }
        name               = "rc-deny"
        priority           = 100
        ruleCollectionType = "FirewallPolicyFilterRuleCollection"
        rules = [{
          destinationAddresses = []
          destinationFqdns     = []
          destinationIpGroups  = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-spoke"]
          destinationPorts     = ["*"]
          ipProtocols          = ["Any"]
          name                 = "deny-p2s-spoke1"
          ruleType             = "NetworkRule"
          sourceAddresses      = []
          sourceIpGroups       = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-p2s"]
          }, {
          destinationAddresses = []
          destinationFqdns     = []
          destinationIpGroups  = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-aws"]
          destinationPorts     = ["*"]
          ipProtocols          = ["Any"]
          name                 = "deny-p2s-aws"
          ruleType             = "NetworkRule"
          sourceAddresses      = []
          sourceIpGroups       = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-p2s"]
        }]
        }, {
        action = {
          type = "Allow"
        }
        name               = "rc-allow"
        priority           = 200
        ruleCollectionType = "FirewallPolicyFilterRuleCollection"
        rules = [{
          destinationAddresses = []
          destinationFqdns     = []
          destinationIpGroups  = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-hq", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-spoke", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-spoke2", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-aws"]
          destinationPorts     = ["22", "80", "443"]
          ipProtocols          = ["TCP", "ICMP"]
          name                 = "allow-branch-to-all"
          ruleType             = "NetworkRule"
          sourceAddresses      = []
          sourceIpGroups       = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-branch"]
          }, {
          destinationAddresses = ["10.12.1.4"]
          destinationFqdns     = []
          destinationIpGroups  = []
          destinationPorts     = ["22", "80", "443"]
          ipProtocols          = ["ICMP", "TCP"]
          name                 = "allow-p2s-app"
          ruleType             = "NetworkRule"
          sourceAddresses      = []
          sourceIpGroups       = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-p2s"]
          }, {
          destinationAddresses = []
          destinationFqdns     = []
          destinationIpGroups  = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-hq", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-branch"]
          destinationPorts     = ["22", "80", "443"]
          ipProtocols          = ["TCP", "ICMP"]
          name                 = "allow-p2s-sites"
          ruleType             = "NetworkRule"
          sourceAddresses      = []
          sourceIpGroups       = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-p2s"]
          }, {
          destinationAddresses = []
          destinationFqdns     = []
          destinationIpGroups  = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-branch", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-spoke", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-spoke2", "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-aws"]
          destinationPorts     = ["22", "80", "443"]
          ipProtocols          = ["TCP", "ICMP"]
          name                 = "allow-hq-to-all"
          ruleType             = "NetworkRule"
          sourceAddresses      = []
          sourceIpGroups       = ["/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/ipGroups/ipg-hq"]
        }]
      }]
    }
  }
  location  = "eastus"
  name      = "DefaultNetworkRuleCollectionGroup"
  parent_id = azapi_resource.res-3.id
  type      = "Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-05-01"
}
resource "azapi_resource" "res-5" {
  body = {
    properties = {
      customDnsServers            = []
      isRoutingPreferenceInternet = false
      p2SConnectionConfigurations = [{
        id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/p2sVpnGateways/${var.p2s_gateway_guid}-eastus-p2s-gw/p2sConnectionConfigurations/P2SConnectionConfigDefault"
        name = "P2SConnectionConfigDefault"
        properties = {
          enableInternetSecurity = true
          routingConfiguration = {
            associatedRouteTable = {
              id = azapi_resource.res-10.id
            }
            propagatedRouteTables = {
              ids = [{
                id = azapi_resource.res-11.id
              }]
              labels = ["none"]
            }
          }
          vpnClientAddressPool = {
            addressPrefixes = ["172.16.100.0/24"]
          }
        }
      }]
      virtualHub = {
        id = azapi_resource.res-9.id
      }
      vpnGatewayScaleUnit = 1
      vpnServerConfiguration = {
        id = azapi_resource.res-19.id
      }
    }
  }
  location  = "eastus"
  name      = "${var.p2s_gateway_guid}-eastus-p2s-gw"
  parent_id = azapi_resource.res-1.id
  type      = "Microsoft.Network/p2sVpnGateways@2025-05-01"
}
resource "azapi_resource" "res-6" {
  body = {
    properties = {
      disableBgpRoutePropagation = false
      routes = [{
        id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/routeTables/rt-branch-lan/routes/to-lab-10-8-via-router"
        name = "to-lab-10-8-via-router"
        properties = {
          addressPrefix    = "10.0.0.0/8"
          nextHopIpAddress = "10.20.0.4"
          nextHopType      = "VirtualAppliance"
        }
        type = "Microsoft.Network/routeTables/routes"
        }, {
        id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/routeTables/rt-branch-lan/routes/to-p2s-via-router"
        name = "to-p2s-via-router"
        properties = {
          addressPrefix    = "172.16.100.0/24"
          nextHopIpAddress = "10.20.0.4"
          nextHopType      = "VirtualAppliance"
        }
        type = "Microsoft.Network/routeTables/routes"
      }]
    }
  }
  location  = "spaincentral"
  name      = "rt-branch-lan"
  parent_id = azapi_resource.res-1.id
  type      = "Microsoft.Network/routeTables@2025-05-01"
}
resource "azapi_resource" "res-7" {
  body = {
    properties = {
      addressPrefix    = "10.0.0.0/8"
      nextHopIpAddress = "10.20.0.4"
      nextHopType      = "VirtualAppliance"
    }
  }
  name      = "to-lab-10-8-via-router"
  parent_id = azapi_resource.res-6.id
  type      = "Microsoft.Network/routeTables/routes@2025-05-01"
}
resource "azapi_resource" "res-8" {
  body = {
    properties = {
      addressPrefix    = "172.16.100.0/24"
      nextHopIpAddress = "10.20.0.4"
      nextHopType      = "VirtualAppliance"
    }
  }
  name      = "to-p2s-via-router"
  parent_id = azapi_resource.res-6.id
  type      = "Microsoft.Network/routeTables/routes@2025-05-01"
}
resource "azapi_resource" "res-9" {
  body = {
    properties = {
      addressPrefix              = "10.10.0.0/22"
      allowBranchToBranchTraffic = false
      azureFirewall = {
        id = azapi_resource.res-2.id
      }
      hubRoutingPreference = "ExpressRoute"
      p2SVpnGateway = {
        id = azapi_resource.res-5.id
      }
      routeTable = {
        routes = []
      }
      sku                     = "Standard"
      virtualHubRouteTableV2s = []
      virtualRouterAsn        = 65515
      virtualRouterAutoScaleConfiguration = {
        minCapacity = 2
      }
      virtualRouterIps = ["10.10.0.133", "10.10.0.134"]
      virtualWan = {
        id = azapi_resource.res-15.id
      }
      vpnGateway = {
        id = azapi_resource.res-16.id
      }
    }
  }
  location  = "eastus"
  name      = "hub-lab3"
  parent_id = azapi_resource.res-1.id
  type      = "Microsoft.Network/virtualHubs@2025-05-01"
}
resource "azapi_resource" "res-10" {
  body = {
    properties = {
      labels = ["default"]
      routes = [{
        destinationType = "CIDR"
        destinations    = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
        name            = "_policy_PrivateTraffic"
        nextHop         = azapi_resource.res-2.id
        nextHopType     = "ResourceId"
      }]
    }
  }
  name      = "defaultRouteTable"
  parent_id = azapi_resource.res-9.id
  type      = "Microsoft.Network/virtualHubs/hubRouteTables@2025-05-01"
}
resource "azapi_resource" "res-11" {
  body = {
    properties = {
      labels = ["none"]
      routes = []
    }
  }
  name      = "noneRouteTable"
  parent_id = azapi_resource.res-9.id
  type      = "Microsoft.Network/virtualHubs/hubRouteTables@2025-05-01"
}
resource "azapi_resource" "res-12" {
  body = {
    properties = {
      allowHubToRemoteVnetTransit         = true
      allowRemoteVnetToUseHubVnetGateways = true
      enableInternetSecurity              = true
      remoteVirtualNetwork = {
        id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/virtualNetworks/VNET-SPOKE1"
      }
      routingConfiguration = {
        associatedRouteTable = {
          id = azapi_resource.res-10.id
        }
        propagatedRouteTables = {
          ids = [{
            id = azapi_resource.res-11.id
          }]
          labels = ["none"]
        }
        vnetRoutes = {
          staticRoutes = []
          staticRoutesConfig = {
            vnetLocalRouteOverrideCriteria = "Contains"
          }
        }
      }
    }
  }
  name      = "conn-spoke1"
  parent_id = azapi_resource.res-9.id
  type      = "Microsoft.Network/virtualHubs/hubVirtualNetworkConnections@2025-05-01"
}
resource "azapi_resource" "res-13" {
  body = {
    properties = {
      allowHubToRemoteVnetTransit         = true
      allowRemoteVnetToUseHubVnetGateways = true
      enableInternetSecurity              = true
      remoteVirtualNetwork = {
        id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-EDGE/providers/Microsoft.Network/virtualNetworks/VNET-SPOKE2"
      }
      routingConfiguration = {
        associatedRouteTable = {
          id = azapi_resource.res-10.id
        }
        propagatedRouteTables = {
          ids = [{
            id = azapi_resource.res-11.id
          }]
          labels = ["none"]
        }
        vnetRoutes = {
          staticRoutes = []
          staticRoutesConfig = {
            vnetLocalRouteOverrideCriteria = "Contains"
          }
        }
      }
    }
  }
  name      = "conn-spoke2"
  parent_id = azapi_resource.res-9.id
  type      = "Microsoft.Network/virtualHubs/hubVirtualNetworkConnections@2025-05-01"
}
resource "azapi_resource" "res-14" {
  body = {
    properties = {
      routingPolicies = [{
        destinations = ["PrivateTraffic"]
        name         = "PrivateTraffic"
        nextHop      = azapi_resource.res-2.id
      }]
    }
  }
  name      = "hubRoutingIntent"
  parent_id = azapi_resource.res-9.id
  type      = "Microsoft.Network/virtualHubs/routingIntent@2025-05-01"
}
resource "azapi_resource" "res-15" {
  body = {
    properties = {
      allowBranchToBranchTraffic = true
      disableVpnEncryption       = false
      type                       = "Standard"
    }
  }
  location  = "eastus"
  name      = "vwan-lab3"
  parent_id = azapi_resource.res-1.id
  type      = "Microsoft.Network/virtualWans@2025-05-01"
}
resource "azapi_resource" "res-16" {
  body = {
    properties = {
      bgpSettings = {
        asn = 65515
        bgpPeeringAddresses = [{
          customBgpIpAddresses = ["169.254.21.2", "169.254.22.2"]
          ipconfigurationId    = "Instance0"
          }, {
          customBgpIpAddresses = ["169.254.21.6", "169.254.21.7"]
          ipconfigurationId    = "Instance1"
        }]
        peerWeight = 0
      }
      connections = [{
        id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnGateways/${var.vpn_gateway_guid}-eastus-gw/vpnConnections/Connection-site-branch"
        name = "Connection-site-branch"
        properties = {
          enableInternetSecurity = false
          remoteVpnSite = {
            id = azapi_resource.res-21.id
          }
          routingConfiguration = {
            associatedRouteTable = {
              id = azapi_resource.res-10.id
            }
            propagatedRouteTables = {
              ids = [{
                id = azapi_resource.res-11.id
              }]
              labels = ["none"]
            }
          }
          vpnLinkConnections = [{
            id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnGateways/${var.vpn_gateway_guid}-eastus-gw/vpnConnections/Connection-site-branch/vpnLinkConnections/link-branch"
            name = "link-branch"
            properties = {
              connectionBandwidth = 10
              dpdTimeoutSeconds   = 45
              enableBgp           = true
              enableRateLimiting  = false
              ipsecPolicies = [{
                dhGroup             = "DHGroup14"
                ikeEncryption       = "AES256"
                ikeIntegrity        = "SHA256"
                ipsecEncryption     = "AES256"
                ipsecIntegrity      = "SHA256"
                pfsGroup            = "PFS14"
                saDataSizeKilobytes = 0
                saLifeTimeSeconds   = 27000
              }]
              routingWeight                  = 0
              useLocalAzureIpAddress         = false
              usePolicyBasedTrafficSelectors = false
              vpnConnectionProtocolType      = "IKEv2"
              vpnGatewayCustomBgpAddresses   = []
              vpnLinkConnectionMode          = "Default"
              vpnSiteLink = {
                id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnSites/site-branch/vpnSiteLinks/link-branch"
              }
            }
          }]
        }
        }, {
        id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnGateways/${var.vpn_gateway_guid}-eastus-gw/vpnConnections/Connection-site-aws"
        name = "Connection-site-aws"
        properties = {
          enableInternetSecurity = false
          remoteVpnSite = {
            id = azapi_resource.res-20.id
          }
          routingConfiguration = {
            associatedRouteTable = {
              id = azapi_resource.res-10.id
            }
            propagatedRouteTables = {
              ids = [{
                id = azapi_resource.res-11.id
              }]
              labels = ["none"]
            }
          }
          vpnLinkConnections = [{
            id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnGateways/${var.vpn_gateway_guid}-eastus-gw/vpnConnections/Connection-site-aws/vpnLinkConnections/link-aws-t1"
            name = "link-aws-t1"
            properties = {
              connectionBandwidth = 10
              dpdTimeoutSeconds   = 0
              enableBgp           = true
              enableRateLimiting  = false
              ipsecPolicies = [{
                dhGroup             = "DHGroup14"
                ikeEncryption       = "AES256"
                ikeIntegrity        = "SHA256"
                ipsecEncryption     = "AES256"
                ipsecIntegrity      = "SHA256"
                pfsGroup            = "PFS14"
                saDataSizeKilobytes = 0
                saLifeTimeSeconds   = 3600
              }]
              routingWeight                  = 0
              useLocalAzureIpAddress         = false
              usePolicyBasedTrafficSelectors = false
              vpnConnectionProtocolType      = "IKEv2"
              vpnGatewayCustomBgpAddresses   = []
              vpnLinkConnectionMode          = "Default"
              vpnSiteLink = {
                id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnSites/site-aws/vpnSiteLinks/link-aws-t1"
              }
            }
            }, {
            id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnGateways/${var.vpn_gateway_guid}-eastus-gw/vpnConnections/Connection-site-aws/vpnLinkConnections/link-aws-t2"
            name = "link-aws-t2"
            properties = {
              connectionBandwidth = 10
              dpdTimeoutSeconds   = 0
              enableBgp           = true
              enableRateLimiting  = false
              ipsecPolicies = [{
                dhGroup             = "DHGroup14"
                ikeEncryption       = "AES256"
                ikeIntegrity        = "SHA256"
                ipsecEncryption     = "AES256"
                ipsecIntegrity      = "SHA256"
                pfsGroup            = "PFS14"
                saDataSizeKilobytes = 0
                saLifeTimeSeconds   = 3600
              }]
              routingWeight                  = 0
              useLocalAzureIpAddress         = false
              usePolicyBasedTrafficSelectors = false
              vpnConnectionProtocolType      = "IKEv2"
              vpnGatewayCustomBgpAddresses   = []
              vpnLinkConnectionMode          = "Default"
              vpnSiteLink = {
                id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnSites/site-aws/vpnSiteLinks/link-aws-t2"
              }
            }
          }]
        }
      }]
      enableBgpRouteTranslationForNat = false
      isRoutingPreferenceInternet     = false
      natRules                        = []
      virtualHub = {
        id = azapi_resource.res-9.id
      }
      vpnGatewayScaleUnit = 1
    }
  }
  location  = "eastus"
  name      = "${var.vpn_gateway_guid}-eastus-gw"
  parent_id = azapi_resource.res-1.id
  type      = "Microsoft.Network/vpnGateways@2025-05-01"
}
resource "azapi_resource" "res-17" {
  body = {
    properties = {
      enableInternetSecurity = false
      remoteVpnSite = {
        id = azapi_resource.res-20.id
      }
      routingConfiguration = {
        associatedRouteTable = {
          id = azapi_resource.res-10.id
        }
        propagatedRouteTables = {
          ids = [{
            id = azapi_resource.res-11.id
          }]
          labels = ["none"]
        }
      }
      vpnLinkConnections = [{
        id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnGateways/${var.vpn_gateway_guid}-eastus-gw/vpnConnections/Connection-site-aws/vpnLinkConnections/link-aws-t1"
        name = "link-aws-t1"
        properties = {
          connectionBandwidth = 10
          dpdTimeoutSeconds   = 0
          enableBgp           = true
          enableRateLimiting  = false
          ipsecPolicies = [{
            dhGroup             = "DHGroup14"
            ikeEncryption       = "AES256"
            ikeIntegrity        = "SHA256"
            ipsecEncryption     = "AES256"
            ipsecIntegrity      = "SHA256"
            pfsGroup            = "PFS14"
            saDataSizeKilobytes = 0
            saLifeTimeSeconds   = 3600
          }]
          routingWeight                  = 0
          useLocalAzureIpAddress         = false
          usePolicyBasedTrafficSelectors = false
          vpnConnectionProtocolType      = "IKEv2"
          vpnGatewayCustomBgpAddresses   = []
          vpnLinkConnectionMode          = "Default"
          vpnSiteLink = {
            id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnSites/site-aws/vpnSiteLinks/link-aws-t1"
          }
        }
        }, {
        id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnGateways/${var.vpn_gateway_guid}-eastus-gw/vpnConnections/Connection-site-aws/vpnLinkConnections/link-aws-t2"
        name = "link-aws-t2"
        properties = {
          connectionBandwidth = 10
          dpdTimeoutSeconds   = 0
          enableBgp           = true
          enableRateLimiting  = false
          ipsecPolicies = [{
            dhGroup             = "DHGroup14"
            ikeEncryption       = "AES256"
            ikeIntegrity        = "SHA256"
            ipsecEncryption     = "AES256"
            ipsecIntegrity      = "SHA256"
            pfsGroup            = "PFS14"
            saDataSizeKilobytes = 0
            saLifeTimeSeconds   = 3600
          }]
          routingWeight                  = 0
          useLocalAzureIpAddress         = false
          usePolicyBasedTrafficSelectors = false
          vpnConnectionProtocolType      = "IKEv2"
          vpnGatewayCustomBgpAddresses   = []
          vpnLinkConnectionMode          = "Default"
          vpnSiteLink = {
            id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnSites/site-aws/vpnSiteLinks/link-aws-t2"
          }
        }
      }]
    }
  }
  name      = "Connection-site-aws"
  parent_id = azapi_resource.res-16.id
  type      = "Microsoft.Network/vpnGateways/vpnConnections@2025-05-01"
}
resource "azapi_resource" "res-18" {
  body = {
    properties = {
      enableInternetSecurity = false
      remoteVpnSite = {
        id = azapi_resource.res-21.id
      }
      routingConfiguration = {
        associatedRouteTable = {
          id = azapi_resource.res-10.id
        }
        propagatedRouteTables = {
          ids = [{
            id = azapi_resource.res-11.id
          }]
          labels = ["none"]
        }
      }
      vpnLinkConnections = [{
        id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnGateways/${var.vpn_gateway_guid}-eastus-gw/vpnConnections/Connection-site-branch/vpnLinkConnections/link-branch"
        name = "link-branch"
        properties = {
          connectionBandwidth = 10
          dpdTimeoutSeconds   = 45
          enableBgp           = true
          enableRateLimiting  = false
          ipsecPolicies = [{
            dhGroup             = "DHGroup14"
            ikeEncryption       = "AES256"
            ikeIntegrity        = "SHA256"
            ipsecEncryption     = "AES256"
            ipsecIntegrity      = "SHA256"
            pfsGroup            = "PFS14"
            saDataSizeKilobytes = 0
            saLifeTimeSeconds   = 27000
          }]
          routingWeight                  = 0
          useLocalAzureIpAddress         = false
          usePolicyBasedTrafficSelectors = false
          vpnConnectionProtocolType      = "IKEv2"
          vpnGatewayCustomBgpAddresses   = []
          vpnLinkConnectionMode          = "Default"
          vpnSiteLink = {
            id = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnSites/site-branch/vpnSiteLinks/link-branch"
          }
        }
      }]
    }
  }
  name      = "Connection-site-branch"
  parent_id = azapi_resource.res-16.id
  type      = "Microsoft.Network/vpnGateways/vpnConnections@2025-05-01"
}
resource "azapi_resource" "res-19" {
  body = {
    properties = {
      aadAuthenticationParameters = {
        aadAudience = "c632b3df-fb67-4d84-bdcf-b95ad541b5c8"
        aadIssuer   = "https://sts.windows.net/${var.tenant_id}/"
        aadTenant   = "https://login.microsoftonline.com/${var.tenant_id}"
      }
      configurationPolicyGroups    = []
      radiusClientRootCertificates = []
      radiusServerAddress          = ""
      radiusServerRootCertificates = []
      radiusServerSecret           = ""
      radiusServers                = []
      vpnAuthenticationTypes       = ["AAD"]
      vpnClientIpsecPolicies       = []
      vpnClientRevokedCertificates = []
      vpnClientRootCertificates    = []
      vpnProtocols                 = ["OpenVPN"]
    }
  }
  location  = "eastus"
  name      = "uvpn-lab3"
  parent_id = azapi_resource.res-1.id
  type      = "Microsoft.Network/vpnServerConfigurations@2025-05-01"
}
resource "azapi_resource" "res-20" {
  body = {
    properties = {
      deviceProperties = {
        deviceVendor    = "others"
        linkSpeedInMbps = 0
      }
      isSecuritySite = false
      o365Policy = {
        breakOutCategories = {
          allow    = false
          default  = false
          optimize = false
        }
      }
      virtualWan = {
        id = azapi_resource.res-15.id
      }
      vpnSiteLinks = [{
        id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnSites/site-aws/vpnSiteLinks/link-aws-t1"
        name = "link-aws-t1"
        properties = {
          bgpProperties = {
            asn               = 64512
            bgpPeeringAddress = "169.254.21.1"
          }
          ipAddress = var.aws_tunnel1_ip
          linkProperties = {
            linkProviderName = "AWS"
            linkSpeedInMbps  = 100
          }
        }
        }, {
        id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnSites/site-aws/vpnSiteLinks/link-aws-t2"
        name = "link-aws-t2"
        properties = {
          bgpProperties = {
            asn               = 64512
            bgpPeeringAddress = "169.254.22.1"
          }
          ipAddress = var.aws_tunnel2_ip
          linkProperties = {
            linkProviderName = "AWS"
            linkSpeedInMbps  = 100
          }
        }
      }]
    }
  }
  location  = "swedencentral"
  name      = "site-aws"
  parent_id = azapi_resource.res-1.id
  type      = "Microsoft.Network/vpnSites@2025-05-01"
}
resource "azapi_resource" "res-21" {
  body = {
    properties = {
      deviceProperties = {
        deviceVendor    = "Other"
        linkSpeedInMbps = 0
      }
      isSecuritySite = false
      o365Policy = {
        breakOutCategories = {
          allow    = false
          default  = false
          optimize = false
        }
      }
      virtualWan = {
        id = azapi_resource.res-15.id
      }
      vpnSiteLinks = [{
        id   = "/subscriptions/${var.subscription_id}/resourceGroups/RG-LAB3-HUB/providers/Microsoft.Network/vpnSites/site-branch/vpnSiteLinks/link-branch"
        name = "link-branch"
        properties = {
          bgpProperties = {
            asn               = 65020
            bgpPeeringAddress = "10.20.255.1"
          }
          ipAddress = var.branch_public_ip
          linkProperties = {
            linkProviderName = "branch-isp"
            linkSpeedInMbps  = 100
          }
        }
      }]
    }
  }
  location  = "spaincentral"
  name      = "site-branch"
  parent_id = azapi_resource.res-1.id
  type      = "Microsoft.Network/vpnSites@2025-05-01"
}
