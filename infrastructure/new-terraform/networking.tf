//networking.tf
resource "azurerm_virtual_network" "main" {
  name                = "${var.project_name}-vnet"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  address_space = ["10.0.0.0/16"]

  tags = {
    project = var.project_name
  }
}

# Dedicated subnet for Azure Application Gateway
resource "azurerm_subnet" "gateway" {
  name                 = "ApplicationGatewaySubnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name

  address_prefixes = ["10.0.1.0/24"]
}

# Private subnet for application servers
resource "azurerm_subnet" "application" {
  name                 = "ApplicationSubnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name

  address_prefixes = ["10.0.2.0/24"]
}

# Dedicated subnet for private endpoints
resource "azurerm_subnet" "private_endpoints" {
  name                 = "PrivateEndpointSubnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name

  address_prefixes = ["10.0.3.0/24"]

  private_endpoint_network_policies = "Disabled"
}
