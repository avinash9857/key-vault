resource "azurerm_network_interface" "niic" {
  name                = var.nic_name
  location            = var.location
  resource_group_name = var.rg_name

  ip_configuration {
    name                          = var.ip_configuration_name
    subnet_id                     = data.azurerm_subnet.subnet_id.id
    public_ip_address_id          = data.azurerm_public_ip.pip_id.id
    private_ip_address_allocation = var.private_ip_address_allocation
  }
}


data "azurerm_key_vault_secret" "username" {
  name         = "vmusername"
  key_vault_id = data.azurerm_key_vault.key_id.id
}

data "azurerm_key_vault_secret" "password" {
  name         = "vmpassword"
  key_vault_id = data.azurerm_key_vault.key_id.id
}


data "azurerm_key_vault" "key_id" {
  name                = "Keyvault00100"
  resource_group_name = "kabir"
}



resource "azurerm_linux_virtual_machine" "virtual" {
  name                = var.vm_name
  resource_group_name = var.rg_name
  location            = var.location
  size                = var.size
  admin_username      = data.azurerm_key_vault_secret.username.value
  admin_password      = data.azurerm_key_vault_secret.password.value
  network_interface_ids = [data.azurerm_network_interface.nic_id.id]
  disable_password_authentication = false


  os_disk {
    caching              = var.caching
    storage_account_type = var.storage_account_type
  }

  source_image_reference {
    publisher = var.publisher
    offer     = var.offer
    sku       = var.sku
    version   = var.version
  }

   custom_data = base64encode(<<-EOF
              #!/bin/bash
              apt update -y
              apt install nginx -y
              systemctl start nginx
              systemctl enable nginx
              EOF
  )
}

data "azurerm_network_interface" "nic_id" {
  name                = var.nic_name
  resource_group_name = var.rg_name
}

data "azurerm_public_ip" "pip_id" {
  name                = var.pip_name
  resource_group_name = var.rg_name
}

data "azurerm_subnet" "subnet_id" {
  name                 = var.subnet_name
  virtual_network_name = var.vnet_name
  resource_group_name  = var.rg_name
}