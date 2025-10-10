variable "proxmox_api_url" {
  description = "Proxmox API URL, e.g. https://proxmox.example.com:8006/api2/json"
}

variable "proxmox_user" {
  description = "Proxmox user, e.g. terraform@pam"
}

# create TF_VAR_proxmox_password environmental variable
# e.g. setting variable in powershell --> $env:TF_VAR_proxmox_password="your_password"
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

variable "proxmox_lvm_storage" {
  description = "lvm thin storage for storing vm disk images e.g. local-lvm"
}

variable "proxmox_dir_storage" {
  description = "local storage of type directory with snippets & import enabled e.g. local"
}

variable "proxmox_bridge" {
  description = "Bridge to attach VM network to (e.g. vmbr0)"
  default     = "vmbr0"
}

variable "cloud_image_url" {
  description = "Remote URL for the cloud image to download directly on Proxmox"
  default     = "https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img"
}

variable "vm_template_name" {
  description = "Name of the template VM"
  default     = "cloud-template"
}

variable "vm_template_vmid" {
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

variable "network_gateway" {
  description = "router gateway address that will be added to all k3s nodes"
  default     = "192.168.0.1"
}

variable "ssh_public_key" {
  description = "ssh public key to login into k3s nodes"
}

variable "k3s_cloud_init_user" {
  description = "Cloud-init user to configure"
  default     = "ubuntu"
}

variable "k3s_node_1_name" {
  description = "k3s node 1 name"
  default = "k3s-node-1"
}

variable "k3s_node_1_vmid" {
  description = "k3s node 1 vmid"
  type        = number
  default     = 9001
}

variable "k3s_node_1_ip_addr" {
  description = "k3s node 1 ip address"
  default = "192.168.0.16/24"
}

variable "k3s_node_2_name" {
  description = "k3s node 2 name"
  default = "k3s-node-2"
}

variable "k3s_node_2_vmid" {
  description = "k3s node 2 vmid"
  type        = number
  default     = 9002
}

variable "k3s_node_2_ip_addr" {
  description = "k3s node 2 ip address"
  default = "192.168.0.17/24"
}

variable "k3s_node_3_name" {
  description = "k3s node 3 name"
  default = "k3s-node-3"
}

variable "k3s_node_3_vmid" {
  description = "k3s node 3 vmid"
  type        = number
  default     = 9003
}

variable "k3s_node_3_ip_addr" {
  description = "k3s node 3 ip address"
  default = "192.168.0.18/24"
}
