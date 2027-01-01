output "resource_group_name" {
  value = data.azurerm_resource_group.main.name
}

output "api_url" {
  value = "https://${azurerm_container_app.api.ingress[0].fqdn}"
}
