# Create one SVI resource per VLAN definition
resource "meraki_appliance_vlan" "all" {
  for_each   = var.vlans
  network_id = var.network_id

  vlan_id      = tonumber(each.key)
  name         = each.value.name
  subnet       = each.value.subnet
  appliance_ip = each.value.ip


}

# Custom resource to delete the default VLAN1 in an appliance network
# This null_resource runs only when the network_id changes
resource "null_resource" "cleanup_default_vlan" {
  triggers = {
    network_id = var.network_id
  }

  # call ./custom/default_vlan_cleanup.py using ./.venv with meraki SDK installed
  provisioner "local-exec" {
    command = <<EOT
      ${path.cwd}/.venv/bin/python ${path.cwd}/custom/default_vlan_cleanup.py \
        --network-id ${var.network_id}
    EOT
  }

  # Make sure this only runs after the real VLANs have been created
  depends_on = [
    meraki_appliance_vlan.all
  ]
}

# Create one static route resource per route definition
resource "meraki_appliance_static_route" "all" {
  for_each   = var.static_routes
  network_id = var.network_id

  name        = each.value.name
  subnet      = each.value.subnet
  gateway_ip  = each.value.gateway_ip
  # enabled      = try(each.value.active, true)
  # in_vpn      = try(each.value.in_vpn, false)

  depends_on = [meraki_appliance_vlan.all]
}
