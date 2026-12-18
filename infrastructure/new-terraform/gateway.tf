
# Public IP for Application Gateway
resource "azurerm_public_ip" "gateway" {
  name                = "${var.project_name}-gateway-pip"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  allocation_method = "Static"
  sku               = "Standard"
  zones             = [var.availability_zone]

  tags = {
    project     = var.project_name
    environment = "assignment-1.3"
  }
}

# Web Application Firewall Policy
resource "azurerm_web_application_firewall_policy" "main" {
  name                = "${var.project_name}-waf-policy"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  policy_settings {
    enabled = true
    mode    = "Prevention"
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }
  }

  tags = {
    project     = var.project_name
    environment = "assignment-1.3"
  }
}

# WAF-enabled Application Gateway
resource "azurerm_application_gateway" "main" {
  # checkov:skip=CKV_AZURE_217:HTTP listener exists only to redirect all HTTP requests to HTTPS.

  name                = "${var.project_name}-appgw"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location

  zones = [var.availability_zone]

  # Attach separate WAF policy
  firewall_policy_id = azurerm_web_application_firewall_policy.main.id

  sku {
    name = "WAF_v2"
    tier = "WAF_v2"
  }

  autoscale_configuration {
    min_capacity = 1
    max_capacity = 2
  }

  gateway_ip_configuration {
    name      = "gateway-ip-config"
    subnet_id = azurerm_subnet.gateway.id
  }

  frontend_port {
    name = "http-port"
    port = 80
  }

  frontend_port {
    name = "https-port"
    port = 443
  }

  frontend_ip_configuration {
    name                 = "public-frontend"
    public_ip_address_id = azurerm_public_ip.gateway.id
  }

  backend_address_pool {
    name = "application-backend-pool"
  }

  backend_http_settings {
    name                  = "application-http-settings"
    cookie_based_affinity = "Disabled"
    path                  = "/"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
    probe_name            = "application-health-probe"
  }

  # Application health probe
  probe {
    name                = "application-health-probe"
    protocol            = "Http"
    host                = "127.0.0.1"
    path                = "/health"
    interval            = 30
    timeout             = 30
    unhealthy_threshold = 3

    match {
      status_code = ["200-399"]
    }
  }

  # HTTP listener for redirection
  http_listener {
    name                           = "http-listener"
    frontend_ip_configuration_name = "public-frontend"
    frontend_port_name             = "http-port"
    protocol                       = "Http"
  }

  # SSL certificate
  ssl_certificate {
    name     = "nimbusretail-certificate"
    data     = filebase64(var.tls_certificate_path)
    password = var.tls_certificate_password
  }

  # HTTPS listener
  http_listener {
    name                           = "https-listener"
    frontend_ip_configuration_name = "public-frontend"
    frontend_port_name             = "https-port"
    protocol                       = "Https"
    ssl_certificate_name           = "nimbusretail-certificate"
  }

  # Redirect HTTP traffic to HTTPS
  redirect_configuration {
    name                 = "http-to-https"
    redirect_type        = "Permanent"
    target_listener_name = "https-listener"
    include_path         = true
    include_query_string = true
  }

  request_routing_rule {
    name                        = "http-redirect-rule"
    priority                    = 100
    rule_type                   = "Basic"
    http_listener_name          = "http-listener"
    redirect_configuration_name = "http-to-https"
  }

  request_routing_rule {
    name                       = "https-routing-rule"
    priority                   = 110
    rule_type                  = "Basic"
    http_listener_name         = "https-listener"
    backend_address_pool_name  = "application-backend-pool"
    backend_http_settings_name = "application-http-settings"
  }

  # Secure TLS policy
  ssl_policy {
    policy_type = "Predefined"
    policy_name = "AppGwSslPolicy20220101S"
  }

  tags = {
    project     = var.project_name
    environment = "assignment-1.3"
  }
}
