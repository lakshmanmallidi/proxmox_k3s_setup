resource "proxmox_virtual_environment_vm" "k3s_node_1" {
  node_name  = var.proxmox_node
  vm_id      = var.k3s_node_1_vmid
  name       = var.k3s_node_1_name
  started    = false

  clone {
    vm_id = proxmox_virtual_environment_vm.template_vm.vm_id
  }

  initialization {
    ip_config {
      ipv4 {
        address = var.k3s_node_1_ip_addr
        gateway = var.network_gateway
      }
    }
    user_data_file_id = proxmox_virtual_environment_file.k3s_master_cloud_init.id
  }
}

resource "proxmox_virtual_environment_vm" "k3s_node_2" {
  node_name  = var.proxmox_node
  vm_id      = var.k3s_node_2_vmid
  name       = var.k3s_node_2_name
  started    = false

  clone {
    vm_id = proxmox_virtual_environment_vm.template_vm.vm_id
  }

  initialization {
    ip_config {
      ipv4 {
        address = var.k3s_node_2_ip_addr
        gateway = var.network_gateway
      }
    }
    user_data_file_id = proxmox_virtual_environment_file.k3s_worker_1_cloud_init.id
  }
}

resource "proxmox_virtual_environment_vm" "k3s_node_3" {
  node_name  = var.proxmox_node
  vm_id      = var.k3s_node_3_vmid
  name       = var.k3s_node_3_name
  started    = false

  clone {
    vm_id = proxmox_virtual_environment_vm.template_vm.vm_id
  }

  initialization {
    ip_config {
      ipv4 {
        address = var.k3s_node_3_ip_addr
        gateway = var.network_gateway
      }
    }
    user_data_file_id = proxmox_virtual_environment_file.k3s_worker_2_cloud_init.id
  }
}