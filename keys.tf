resource "tls_private_key" "k3s_nodes_ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Write the private key to a file so you can use it later for SSH
resource "local_file" "ssh_private_key_file" {
  content  = tls_private_key.k3s_nodes_ssh_key.private_key_pem
  filename = pathexpand("~/.ssh/k3s_nodes_ssh_key.pem")
  file_permission = "0600" 
}

resource "random_password" "k3s_node_token" {
  length           = 32
  special          = true
  override_special = "!#$%&*()-_=+" # Characters K3s usually accepts
  min_special      = 4
}