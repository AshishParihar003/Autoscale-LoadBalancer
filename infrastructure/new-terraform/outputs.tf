//outputs.tf
output "resource_group_name" {
  description = "Assignment resource group"
  value       = azurerm_resource_group.main.name
}

output "virtual_network_id" {
  description = "Azure Virtual Network ID"
  value       = azurerm_virtual_network.main.id
}

output "gateway_subnet_id" {
  description = "Application Gateway subnet ID"
  value       = azurerm_subnet.gateway.id
}

output "application_subnet_id" {
  description = "Application subnet ID"
  value       = azurerm_subnet.application.id
}

output "gateway_nsg_id" {
  description = "Gateway Network Security Group ID"
  value       = azurerm_network_security_group.gateway.id
}

output "application_nsg_id" {
  description = "Application Network Security Group ID"
  value       = azurerm_network_security_group.application.id
}

output "application_gateway_public_ip" {
  description = "Public IP of the Application Gateway"
  value       = azurerm_public_ip.gateway.ip_address
}

output "application_gateway_id" {
  description = "Application Gateway resource ID"
  value       = azurerm_application_gateway.main.id
}

output "virtual_machine_id" {
  description = "Standalone Azure VM ID"
  value       = azurerm_linux_virtual_machine.app.id
}

output "virtual_machine_name" {
  description = "Standalone Azure VM name"
  value       = azurerm_linux_virtual_machine.app.name
}

output "virtual_machine_private_ip" {
  description = "Standalone Azure VM private IP"
  value       = azurerm_network_interface.app.private_ip_address
}


output "storage_account_name" {
  value = azurerm_storage_account.main.name
}

output "storage_account_id" {
  value = azurerm_storage_account.main.id
}

output "storage_blob_endpoint" {
  value = azurerm_storage_account.main.primary_blob_endpoint
}