
# =====================================================
# APPLICATION GATEWAY NETWORK SECURITY GROUP
# =====================================================

resource "azurerm_network_security_group" "gateway" {
  # checkov:skip=CKV_AZURE_160:Public HTTP is required only for Application Gateway HTTPS redirection.

  name                = "${var.project_name}-gateway-nsg"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  # Public HTTP traffic (redirected to HTTPS by Application Gateway)
  security_rule {
    name                       = "Allow-HTTP-Internet"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  # Public HTTPS traffic
  security_rule {
    name                       = "Allow-HTTPS-Internet"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  # Application Gateway infrastructure management
  security_rule {
    name                       = "Allow-GatewayManager"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "65200-65535"
    source_address_prefix      = "GatewayManager"
    destination_address_prefix = "*"
  }

  tags = {
    project     = var.project_name
    environment = "assignment-1.3"
  }
}


# =====================================================
# APPLICATION SUBNET NETWORK SECURITY GROUP
# =====================================================

resource "azurerm_network_security_group" "application" {
  name                = "${var.project_name}-application-nsg"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  # Allow application traffic only from Application Gateway
  security_rule {
    name                       = "Allow-HTTP-From-Gateway"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "10.0.1.0/24"
    destination_address_prefix = "10.0.2.0/24"
  }

  # Allow outbound HTTPS for package updates and services
  security_rule {
    name                       = "Allow-HTTPS-Outbound"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "10.0.2.0/24"
    destination_address_prefix = "Internet"
  }

  tags = {
    project     = var.project_name
    environment = "assignment-1.3"
  }
}


# =====================================================
# PRIVATE ENDPOINT NETWORK SECURITY GROUP
# =====================================================

resource "azurerm_network_security_group" "private_endpoints" {
  name                = "${var.project_name}-private-endpoints-nsg"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  tags = {
    project     = var.project_name
    environment = "assignment-1.3"
  }
}


# =====================================================
# SUBNET - NSG ASSOCIATIONS
# =====================================================

resource "azurerm_subnet_network_security_group_association" "gateway" {
  subnet_id                 = azurerm_subnet.gateway.id
  network_security_group_id = azurerm_network_security_group.gateway.id
}

resource "azurerm_subnet_network_security_group_association" "application" {
  subnet_id                 = azurerm_subnet.application.id
  network_security_group_id = azurerm_network_security_group.application.id
}

resource "azurerm_subnet_network_security_group_association" "private_endpoints" {
  subnet_id                 = azurerm_subnet.private_endpoints.id
  network_security_group_id = azurerm_network_security_group.private_endpoints.id
}
