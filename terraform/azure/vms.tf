resource "azurerm_linux_virtual_machine" "no_disk_encryption" {
  name                = "vm-noenc"
  resource_group_name = "rg-test"
  location            = "eastus"
  size                = "Standard_B1s"
  admin_username      = "azureuser"
  admin_password      = "Password123!"
  disable_password_authentication = false

  network_interface_ids = ["/subscriptions/x/resourceGroups/rg/providers/Microsoft.Network/networkInterfaces/nic1"]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "18.04-LTS"
    version   = "latest"
  }
}

resource "azurerm_postgresql_server" "weak" {
  name                = "pg-weak"
  location            = "eastus"
  resource_group_name = "rg-test"
  sku_name            = "B_Gen5_1"
  version             = "9.5"
  administrator_login = "psqladmin"
  administrator_login_password = "Password123!"
  storage_mb          = 5120

  ssl_enforcement_enabled       = false
  ssl_minimal_tls_version_enforced = "TLS1_0"
  public_network_access_enabled = true
  geo_redundant_backup_enabled  = false
  backup_retention_days         = 7
  infrastructure_encryption_enabled = false
}

resource "azurerm_app_service" "no_https" {
  name                = "appsvc-nohttps"
  location            = "eastus"
  resource_group_name = "rg-test"
  app_service_plan_id = "/subscriptions/x/plans/p1"

  https_only          = false
  client_cert_enabled = false

  site_config {
    min_tls_version  = "1.0"
    http2_enabled    = false
    ftps_state       = "AllAllowed"
    use_32_bit_worker_process = true
  }

  auth_settings {
    enabled = false
  }
}

resource "azurerm_redis_cache" "no_tls" {
  name                = "redis-notls"
  location            = "eastus"
  resource_group_name = "rg-test"
  capacity            = 1
  family              = "C"
  sku_name            = "Basic"
  enable_non_ssl_port = true
  minimum_tls_version = "1.0"
}
