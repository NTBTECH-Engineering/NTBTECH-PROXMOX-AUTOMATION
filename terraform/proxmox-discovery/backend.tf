terraform {
  backend "azurerm" {
    storage_account_name = "demotfstateexample001"
    container_name       = "tfstate"
    key                  = "proxmox-discovery.tfstate"
    use_azuread_auth     = true
    use_cli              = false
  }
}
