terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
    }
  }
}

provider "proxmox" {
  endpoint = var.proxmox_api_url
  username = var.proxmox_user
  password = var.proxmox_password
  insecure = var.pm_tls_insecure
}

resource "proxmox_virtual_environment_vm" "template_vm" {
  node_name = var.proxmox_node
  vm_id     = var.vm_template_vmid
  name      = var.vm_template_name
  template  = true

  cpu {
    cores = var.vm_cores
  }

  memory {
    dedicated = var.vm_memory_mb
  }

  agent {
    enabled = true
  }

  # Ensure the VM boots from scsi0 first
  boot_order = ["scsi0"]

  network_device {
    bridge = var.proxmox_bridge
    model  = "virtio"
  }

  serial_device {
    device = "socket"
  }

  vga {
    type = "serial0"
  }

  started = false

  initialization {
    # attaching cloud init drive into storage
    datastore_id = var.proxmox_storage
    interface    = "ide2"

    # Configure the user account that will be written to the cloud-init datasource.
    user_account {
      username = var.k3s_cloud_init_user
      password = var.k3s_cloud_init_password
    }
  }
}

resource "null_resource" "proxmox_ssh_import" {
  # Re-run when image URL, target VMID, or storage change
  triggers = {
    image      = var.cloud_image_url
    vmid       = tostring(var.vm_template_vmid)
    dst_store  = var.proxmox_storage
    # Force re-run when the upload script changes
    script_md5 = filemd5("${path.module}/import_cloud_image.sh")
  }

  depends_on = [proxmox_virtual_environment_vm.template_vm]

  connection {
    type     = "ssh"
    host     = element(split(":", trimprefix(var.proxmox_api_url, "https://")), 0)
    # If proxmox_user contains a realm (user@realm) strip the @realm for SSH
    user     = element(split("@", var.proxmox_user), 0)
    password = var.proxmox_password
    timeout  = "2m"
  }

  provisioner "file" {
    source      = "${path.module}/import_cloud_image.sh"
    destination = "/tmp/import_cloud_image.sh"
  }

  provisioner "remote-exec" {
    inline = [
      "chmod +x /tmp/import_cloud_image.sh",
      "/tmp/import_cloud_image.sh '${var.cloud_image_url}' '${var.vm_template_vmid}' '${var.proxmox_storage}' '${var.proxmox_node}'"
    ]
  }
}

resource "proxmox_virtual_environment_vm" "k3s_node_1" {
  node_name  = var.proxmox_node
  vm_id      = var.k3s_node_1_vmid
  name       = var.k3s_node_1_name
  depends_on = [null_resource.proxmox_ssh_import]
  started    = false

  clone {
    vm_id = 9000
  }

  initialization {
    ip_config {
      ipv4 {
        address = var.k3s_node_1_ip_addr
        gateway = var.network_gateway
      }
    }
  }
}

resource "proxmox_virtual_environment_vm" "k3s_node_2" {
  node_name  = var.proxmox_node
  vm_id      = var.k3s_node_2_vmid
  name       = var.k3s_node_2_name
  depends_on = [null_resource.proxmox_ssh_import]
  started    = false

  clone {
    vm_id = 9000
  }

  initialization {
    ip_config {
      ipv4 {
        address = var.k3s_node_2_ip_addr
        gateway = var.network_gateway
      }
    }
  }
}

resource "proxmox_virtual_environment_vm" "k3s_node_3" {
  node_name  = var.proxmox_node
  vm_id      = var.k3s_node_3_vmid
  name       = var.k3s_node_3_name
  depends_on = [null_resource.proxmox_ssh_import]
  started    = false

  clone {
    vm_id = 9000
  }

  initialization {
    ip_config {
      ipv4 {
        address = var.k3s_node_3_ip_addr
        gateway = var.network_gateway
      }
    }
  }
}