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
  # Alternative: use API token fields supported by provider (api_token etc.)
}

resource "proxmox_virtual_environment_vm" "template_vm" {
  node_name = var.proxmox_node
  vm_id     = var.vmid
  name      = var.vm_name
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

  # Enable serial console and route VGA to the serial device. Use the
  # provider-supported blocks rather than top-level arguments.
  # See provider docs: serial_device is commonly required for some cloud images.
  serial_device {
    device = "socket"
  }

  vga {
    # route VGA to the serial device
    type = "serial0"
  }

  # Create VM in stopped state so we can import a disk into it from the
  # Proxmox host (some target storages don't allow direct content import).
  started = false
  # Configure cloud-init user/password via Terraform variables
  # Configure cloud-init using the provider-supported `initialization` block.
  # This replaces unsupported top-level attributes like `ciuser`/`cipassword`/`ide2`.
  initialization {
    # The datastore where the cloud-init drive will be created (e.g. 'local' or other file-based datastore)
    datastore_id = var.proxmox_storage

    # Interface controls which IDE interface will be used for the cloud-init drive on the VM.
    # Commonly `ide2` is used for cloud-init ISOs on Proxmox.
    interface = "ide2"

    # Configure the user account that will be written to the cloud-init datasource.
    user_account {
      username = var.k3s_cloud_init_user
      password = var.k3s_cloud_init_password
      # Do not set SSH keys here per user request
    }
  }
}

resource "null_resource" "proxmox_ssh_import" {
  # Re-run when image URL, target VMID, or storage change
  triggers = {
    image     = var.cloud_image_url
    vmid      = tostring(var.vmid)
    dst_store = var.proxmox_storage
    file_store = var.download_datastore
    # Force re-run when the upload script changes
    script_md5 = filemd5("${path.module}/import_cloud_image.sh")
  }

  depends_on = [proxmox_virtual_environment_vm.template_vm]

  # For testing we do not depend on the VM resource; keep this simple.
  #depends_on = [proxmox_virtual_environment_vm.template_vm]

  connection {
    type     = "ssh"
    host     = var.proxmox_ssh_host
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
      # Ensure the temporary directory exists and then run the import script with deterministic filename
      "mkdir -p '${var.tmp_dir}' && /tmp/import_cloud_image.sh '${var.cloud_image_url}' '${var.tmp_filename}' '${var.vmid}' '${var.proxmox_storage}' '${var.proxmox_node}' '${var.tmp_dir}'"
    ]
  }
}
