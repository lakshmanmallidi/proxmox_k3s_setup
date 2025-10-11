# K3s 3-Node Cluster on Proxmox with Terraform

This repository contains Terraform configurations to automatically deploy a 3-node K3s Kubernetes cluster on Proxmox VE. It creates one master node and two worker nodes with automated K3s installation and configuration.

## Architecture

- **k3s-node-1**: Master node with cluster initialization
- **k3s-node-2**: Worker node 
- **k3s-node-3**: Worker node

All nodes are deployed using Ubuntu 22.04 LTS cloud images with cloud-init for automated configuration.

## Prerequisites

### Proxmox Server Setup

After installing Proxmox VE, you need to configure storage for Terraform to work properly:

1. **Enable Snippets and Import on Directory Storage** (usually `local`):
   - Go to **Datacenter → Storage → local**
   - Click **Edit**
   - In **Content**, ensure both **Snippets** and **Disk image** are checked
   - Click **OK**

This is the only manual configuration required on the Proxmox side.

### Local Machine Requirements

- [Terraform](https://terraform.io) installed
- SSH access to your Proxmox server
- A valid SSH public key

## Configuration

### 1. Clone the Repository

```bash
git clone <repository-url>
cd proxmox_k3s_setup
```

### 2. Configure Variables

Edit `terraform.tfvars` with your specific values:

```hcl
# Proxmox Connection
proxmox_api_url = "https://YOUR_PROXMOX_IP:8006/api2/json"
proxmox_user = "root@pam"
proxmox_node = "YOUR_PROXMOX_NODE_NAME"

# Storage Configuration
proxmox_lvm_storage = "local-lvm"    # LVM storage for VM disks
proxmox_dir_storage = "local"        # Directory storage with snippets enabled

# Network Configuration  
network_gateway = "192.168.0.1"
proxmox_bridge = "vmbr0"

# VM Configuration
vm_cores = 1
vm_memory_mb = 1024
disk_size_gb = 30

# SSH Access
ssh_public_key = "YOUR_SSH_PUBLIC_KEY"
k3s_cloud_init_user = "ubuntu"

# Node IP Addresses (adjust to your network)
k3s_node_1_ip_addr = "192.168.0.16/24"  # Master
k3s_node_2_ip_addr = "192.168.0.17/24"  # Worker 1
k3s_node_3_ip_addr = "192.168.0.18/24"  # Worker 2
```

### 3. Set Proxmox Password

Set your Proxmox password as an environment variable:

```bash
# Linux/macOS
export TF_VAR_proxmox_password="your_proxmox_password"

# Windows PowerShell
$env:TF_VAR_proxmox_password="your_proxmox_password"
```

## Deployment

### 1. Initialize Terraform

```bash
terraform init
```

### 2. Plan the Deployment

```bash
terraform plan
```

**Note**: Terraform automatically loads `terraform.tfvars` - no `-var-file` flag needed.

### 3. Deploy the Cluster

```bash
terraform apply
```

The deployment process will:
1. Download Ubuntu 22.04 cloud image to Proxmox
2. Create a VM template
3. Generate SSH keys for cluster access
4. Create cloud-init configurations for each node
5. Deploy 3 VMs (1 master, 2 workers)
6. Automatically install and configure K3s

## What Gets Created

### Infrastructure
- **VM Template**: Ubuntu 22.04 cloud template for cloning
- **3 Virtual Machines**: Master + 2 worker nodes
- **SSH Key Pair**: Automatically generated for cluster access
- **K3s Token**: Random secure token for node joining

### K3s Configuration
- **Master Node**: K3s server with cluster initialization
- **Worker Nodes**: K3s agents that join the master
- **Networking**: Default CNI with Traefik disabled
- **Access**: Kubeconfig with 644 permissions for easy access

## Post-Deployment Access

### SSH Access

SSH keys are automatically generated and saved to `~/.ssh/k3s_nodes_ssh_key.pem`:

```bash
# SSH to master node
ssh -i ~/.ssh/k3s_nodes_ssh_key.pem ubuntu@192.168.0.16

# SSH to worker nodes
ssh -i ~/.ssh/k3s_nodes_ssh_key.pem ubuntu@192.168.0.17
ssh -i ~/.ssh/k3s_nodes_ssh_key.pem ubuntu@192.168.0.18
```

### Kubernetes Access

Access kubectl from the master node:

```bash
ssh -i ~/.ssh/k3s_nodes_ssh_key.pem ubuntu@192.168.0.16
kubectl get nodes
```

Or copy the kubeconfig to your local machine:

```bash
scp -i ~/.ssh/k3s_nodes_ssh_key.pem ubuntu@192.168.0.16:/etc/rancher/k3s/k3s.yaml ~/.kube/config
# Edit ~/.kube/config and replace 127.0.0.1 with your master node IP (192.168.0.16)
```

## File Structure

```
├── main.tf                 # Terraform provider configuration
├── variables.tf            # Variable definitions
├── terraform.tfvars       # Variable values (customize this)
├── template.tf             # VM template creation
├── k3s_nodes.tf           # K3s node VM definitions
├── k3s_cloud_inits.tf     # Cloud-init configurations
├── keys.tf                # SSH key and K3s token generation
└── README.md              # This file
```

## Customization

### Node Configuration

Modify `variables.tf` or `terraform.tfvars` to adjust:
- VM resources (CPU, memory, disk)
- IP addresses and network settings
- Node names and VM IDs
- K3s installation parameters

### K3s Configuration

Edit `k3s_cloud_inits.tf` to modify:
- K3s installation flags
- Additional software installation
- Custom cloud-init scripts

## Troubleshooting

### Common Issues

1. **Storage Error**: Ensure `local` storage has `Snippets` and `Disk image` enabled
2. **Network Issues**: Verify IP addresses don't conflict with existing devices
3. **SSH Access**: Check that your SSH public key is correctly formatted
4. **VM Template**: If template creation fails, check Proxmox storage permissions

### Checking Cloud-Init Logs

```bash
# SSH into a node and check cloud-init status
ssh -i ~/.ssh/k3s_nodes_ssh_key.pem ubuntu@<node-ip>
sudo cloud-init status
sudo journalctl -u cloud-final
```

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

This will remove all VMs, templates, and associated resources from Proxmox.

## License

MIT License - feel free to modify and distribute.
