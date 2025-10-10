resource "proxmox_virtual_environment_download_file" "cloud_image_import" {
  node_name    = var.proxmox_node
  datastore_id = var.proxmox_dir_storage
  content_type = "import" 
  url          = var.cloud_image_url
  file_name    = "ubuntu-cloud.qcow2"
}

resource "proxmox_virtual_environment_vm" "template_vm" {
  node_name  = var.proxmox_node
  vm_id      = var.vm_template_vmid
  name       = var.vm_template_name
  template   = true
  started    = false
  boot_order = ["scsi0"]

  cpu {
    cores = var.vm_cores
  }

  memory {
    dedicated = var.vm_memory_mb
  }

  agent {
    enabled = true
  }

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

  disk {
    interface    = "scsi0"
    datastore_id = var.proxmox_lvm_storage
    size         = var.disk_size_gb
    import_from  = proxmox_virtual_environment_download_file.cloud_image_import.id
    
    # Optional settings for the final disk
    iothread     = true
    cache        = "writeback"
  }

  initialization {
    # attaching cloud init drive into storage
    datastore_id = var.proxmox_lvm_storage
    interface    = "ide2"
  }
}