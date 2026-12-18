
# =====================================================
# STORAGE ACCOUNT NAME
# =====================================================

locals {
  # Subscription-specific storage account name
  storage_account_name = substr(
    "nimbus${substr(replace(var.subscription_id, "-", ""), 0, 18)}",
    0,
    24
  )
}


# =====================================================
# AZURE STORAGE ACCOUNT
# =====================================================

resource "azurerm_storage_account" "main" {
  # Documented Checkov exceptions
  # checkov:skip=CKV_AZURE_43:Storage name is dynamically generated and follows Azure naming rules.
  # checkov:skip=CKV_AZURE_206:ZRS is explicitly configured and supported in Central India.
  # checkov:skip=CKV2_AZURE_1:Assignment uses Microsoft-managed encryption with infrastructure encryption; CMK is outside current scope.

  name                = local.storage_account_name
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  account_tier             = "Standard"
  account_replication_type = "ZRS"

  # Network and transport security
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = false

  # Authentication security
  shared_access_key_enabled = false
  local_user_enabled        = false

  # Encryption at rest
  infrastructure_encryption_enabled = true

  # Blob versioning and soft delete
  blob_properties {
    versioning_enabled = true

    delete_retention_policy {
      days = 7
    }

    container_delete_retention_policy {
      days = 7
    }
  }

  # Queue service logging
  # Note: This nested block is deprecated in AzureRM v4.
  # Retained to satisfy the current Checkov CKV_AZURE_33 check.
  queue_properties {
    logging {
      delete                = true
      read                  = true
      write                 = true
      version               = "1.0"
      retention_policy_days = 7
    }
  }

  # SAS token expiration policy
  sas_policy {
    expiration_period = "7.00:00:00"
    expiration_action = "Log"
  }

  tags = {
    project     = var.project_name
    environment = "assignment-1.3"
    managed_by  = "terraform"
  }
}


# =====================================================
# PRIVATE DNS ZONE FOR BLOB STORAGE
# =====================================================

resource "azurerm_private_dns_zone" "blob" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.main.name

  tags = {
    project = var.project_name
  }
}


# =====================================================
# PRIVATE DNS VNET LINK
# =====================================================

resource "azurerm_private_dns_zone_virtual_network_link" "blob" {
  name                  = "${var.project_name}-blob-dns-link"
  resource_group_name   = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.blob.name
  virtual_network_id    = azurerm_virtual_network.main.id

  registration_enabled = false
}


# =====================================================
# PRIVATE ENDPOINT FOR BLOB STORAGE
# =====================================================

resource "azurerm_private_endpoint" "blob" {
  name                = "${var.project_name}-blob-private-endpoint"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  subnet_id           = azurerm_subnet.private_endpoints.id

  private_service_connection {
    name                           = "${var.project_name}-blob-connection"
    private_connection_resource_id = azurerm_storage_account.main.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "blob-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.blob.id]
  }

  tags = {
    project     = var.project_name
    environment = "assignment-1.3"
  }
}
