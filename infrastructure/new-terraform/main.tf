
//main.tf
resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    project     = var.project_name
    environment = "assignment-1.3"
    managed_by  = "terraform"
  }
}