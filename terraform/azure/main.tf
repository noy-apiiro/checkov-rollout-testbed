resource "azurerm_storage_account" "insecure" {
  name                     = "insecurestg001"
  resource_group_name      = "rg-test"
  location                 = "eastus"
  account_tier             = "Standard"
  account_replication_type = "LRS"

  enable_https_traffic_only = false
  min_tls_version           = "TLS1_0"
  allow_blob_public_access  = true
  shared_access_key_enabled = true

  network_rules {
    default_action = "Allow"
    bypass         = ["AzureServices"]
  }
}

resource "azurerm_storage_container" "public" {
  name                  = "public-container"
  storage_account_name  = azurerm_storage_account.insecure.name
  container_access_type = "container"
}

resource "azurerm_sql_server" "weak" {
  name                         = "sqlserver-weak"
  resource_group_name          = "rg-test"
  location                     = "eastus"
  version                      = "12.0"
  administrator_login          = "sqladmin"
  administrator_login_password = "P@ssw0rd1"
  public_network_access_enabled = true
  minimum_tls_version          = "1.0"
}

resource "azurerm_sql_firewall_rule" "allow_all" {
  name                = "allow-all"
  resource_group_name = "rg-test"
  server_name         = azurerm_sql_server.weak.name
  start_ip_address    = "0.0.0.0"
  end_ip_address      = "255.255.255.255"
}

resource "azurerm_key_vault" "open" {
  name                = "open-kv"
  location            = "eastus"
  resource_group_name = "rg-test"
  tenant_id           = "00000000-0000-0000-0000-000000000000"
  sku_name            = "standard"

  purge_protection_enabled        = false
  soft_delete_retention_days      = 1
  enabled_for_disk_encryption     = false
  enabled_for_template_deployment = true

  network_acls {
    default_action = "Allow"
    bypass         = "None"
  }
}

resource "azurerm_kubernetes_cluster" "rbac_off" {
  name                = "aks-norbac"
  location            = "eastus"
  resource_group_name = "rg-test"
  dns_prefix          = "aks"
  role_based_access_control_enabled = false
  azure_policy_enabled = false

  default_node_pool {
    name       = "default"
    node_count = 1
    vm_size    = "Standard_D2_v2"
  }

  network_profile {
    network_plugin = "kubenet"
  }
}

resource "azurerm_network_security_rule" "ssh_from_anywhere" {
  name                        = "ssh-from-anywhere"
  resource_group_name         = "rg-test"
  network_security_group_name = "nsg-test"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
}
