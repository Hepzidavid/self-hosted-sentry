output "vm_public_ip" {
  description = "Public IP of the VM"
  value       = azurerm_public_ip.public_ip.ip_address
}

output "resource_group" {
  description = "Resource Group Name"
  value       = azurerm_resource_group.rg.name
}

output "ssh_private_key" {
  description = "Private key to access the VM"
  value       = tls_private_key.ssh_key.private_key_pem
  sensitive   = true
}
