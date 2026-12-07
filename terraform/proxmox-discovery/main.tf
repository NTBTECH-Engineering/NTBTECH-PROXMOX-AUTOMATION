terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "= 0.123.1"
    }
  }
}

provider "proxmox" {
  insecure = false
}

data "proxmox_virtual_environment_nodes" "cluster" {}

output "proxmox_nodes" {
  value = data.proxmox_virtual_environment_nodes.cluster.names
}
