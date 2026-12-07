terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "= 0.123.1"
    }
  }

  backend "azurerm" {
    storage_account_name = "demotfstateexample001"
    container_name       = "tfstate"
    key                  = "proxmox-vm-provisioning.tfstate"
    use_azuread_auth     = true
    use_cli              = false
  }
}

provider "proxmox" {
  insecure = false
}

variable "ssh_public_key" {
  description = "SSH public key for the Ubuntu automation account"
  type        = string
}

locals {
  virtual_machines = {
    "DEMO-MONITOR" = {
      vm_id       = 460
      node_name   = "node-b"
      template_id = 9501
      cores       = 4
      memory      = 8192
      disk_size   = 100
      datastore   = "demo-shared-storage"
      bridge      = "vmbr10"
    }
  }
}

resource "proxmox_virtual_environment_vm" "ntb_vm" {

  for_each = local.virtual_machines

  name        = each.key
  description = "NTBTECH infrastructure managed by Terraform"
  node_name   = each.value.node_name
  vm_id       = each.value.vm_id
  pool_id     = "DEMO-TERRAFORM"

  started = true
  on_boot = true

  clone {
    vm_id        = each.value.template_id
    node_name    = each.value.node_name
    full         = true
    datastore_id = each.value.datastore
  }

  cpu {
    cores = each.value.cores
    type  = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  scsi_hardware = "virtio-scsi-pci"

  disk {
    datastore_id = each.value.datastore
    interface    = "scsi0"
    size         = each.value.disk_size
  }

  network_device {
    bridge = each.value.bridge
    model  = "virtio"
  }

  agent {
  enabled = true
  timeout = "30s"
}

    initialization {
  datastore_id = each.value.datastore
  interface    = "ide2"

  dns {
    domain  = "example.com"
    servers = ["192.0.2.40", "192.0.2.50"]
  }

  ip_config {
    ipv4 {
      address = "192.0.2.70/24"
      gateway = "192.0.2.1"
    }
  }

  user_account {
    username = "ubuntu"
    keys     = [var.ssh_public_key]
  }
}

  boot_order = ["scsi0"]

  operating_system {
    type = "l26"
  }

  lifecycle {
    prevent_destroy = true
  }
}

output "virtual_machines" {
  description = "NTBTECH Terraform-managed virtual machines"

  value = {
    for name, vm in proxmox_virtual_environment_vm.ntb_vm :
    name => {
      vm_id     = vm.vm_id
      node_name = vm.node_name
      ipv4      = vm.ipv4_addresses
    }
  }
}
