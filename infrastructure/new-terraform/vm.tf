
# ==========================================
# NimbusRetail - Standalone Azure VM
# ==========================================

# 1. Network Interface
resource "azurerm_network_interface" "app" {
  name                = "${var.project_name}-vm-nic"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.application.id
    private_ip_address_allocation = "Dynamic"
  }

  tags = {
    project     = var.project_name
    environment = "assignment-1.3"
    managed_by  = "terraform"
  }
}

# 2. Standalone Ubuntu Virtual Machine
resource "azurerm_linux_virtual_machine" "app" {
  name                = "${var.project_name}-vm"
  computer_name       = "nimbusretail-vm"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  size = var.vm_size

  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.app.id
  ]

  # SSH authentication
  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  # OS disk
  os_disk {
    name                 = "${var.project_name}-os-disk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # Ubuntu 22.04 LTS
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  # Install Nginx and configure application
  custom_data = base64encode(<<-CLOUDINIT
    #cloud-config
    package_update: true

    packages:
      - nginx

    write_files:
      - path: /var/www/html/index.html
        permissions: "0644"
        content: |
          <!DOCTYPE html>
          <html>
          <head>
            <title>NimbusRetail</title>
          </head>
          <body>
            <h1>NimbusRetail Application</h1>
            <p>Served by standalone Azure Virtual Machine.</p>
          </body>
          </html>

      - path: /var/www/html/health
        permissions: "0644"
        content: "healthy"

    runcmd:
      - systemctl enable nginx
      - systemctl restart nginx
  CLOUDINIT
  )

  tags = {
    project     = var.project_name
    environment = "assignment-1.3"
    managed_by  = "terraform"
  }
}

# 3. Connect VM NIC to Application Gateway Backend Pool
resource "azurerm_network_interface_application_gateway_backend_address_pool_association" "app" {
  network_interface_id  = azurerm_network_interface.app.id
  ip_configuration_name = "internal"

  backend_address_pool_id = one([
    for pool in azurerm_application_gateway.main.backend_address_pool :
    pool.id if pool.name == "application-backend-pool"
  ])
}
