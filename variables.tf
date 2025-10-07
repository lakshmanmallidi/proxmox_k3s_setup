variable "proxmox_api_url" {
  description = "Proxmox API URL, e.g. https://proxmox.example.com:8006/api2/json"
}

variable "proxmox_user" {
  description = "Proxmox user, e.g. terraform@pam"
}

variable "proxmox_password" {
  description = "Proxmox password (if not using API token)"
  sensitive   = true
}

variable "pm_tls_insecure" {
  description = "Skip TLS verification for self-signed Proxmox"
  type        = bool
  default     = true
}

variable "proxmox_node" {
  description = "Proxmox node name where to upload the image and create the VM"
}

variable "proxmox_storage" {
  description = "Storage name in Proxmox to upload the image to (e.g. local, local-lvm)"
}

variable "proxmox_bridge" {
  description = "Bridge to attach VM network to (e.g. vmbr0)"
  default     = "vmbr0"
}



variable "cloud_image_url" {
  description = "Remote URL for the cloud image to download directly on Proxmox"
  default     = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
}

variable "download_datastore" {
  description = "Datastore name where Proxmox should download the raw image file (must be file-based, e.g. local)"
  default     = "local"
}

variable "proxmox_ssh_host" {
  description = "Host/IP used for SSH connection to Proxmox (defaults to API host)"
  default     = "192.168.0.15"
}

/* Use the API user/password variables for SSH operations as well
   (proxmox_user and proxmox_password). This avoids duplicate secrets. */

variable "tmp_dir" {
  description = "Temporary directory on Proxmox host to download the image"
  default     = "/tmp/proxmox-import"
}

variable "tmp_filename" {
  description = "Temporary filename to use for the downloaded image"
  default     = "jammy-server-cloudimg-amd64.img"
}

variable "vm_name" {
  description = "Name of the template VM"
  default     = "cloud-template"
}

variable "vmid" {
  description = "Numeric VMID for the template (unique)"
  default     = 9000
}

variable "vm_cores" {
  description = "Number of CPU cores"
  default     = 2
}

variable "vm_memory_mb" {
  description = "Memory in MB"
  default     = 2048
}

variable "disk_size_gb" {
  description = "Disk size in GB (number, e.g. 8)"
  type        = number
  default     = 8
}

variable "k3s_cloud_init_user" {
  description = "Cloud-init user to configure"
  default     = "ubuntu"
}

variable "k3s_cloud_init_password" {
  description = "Cloud-init password (optional)"
  sensitive   = true
}
