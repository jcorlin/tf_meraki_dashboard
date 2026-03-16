#############################################
# Outputs: MX VLANs
#############################################

# List of all VLAN IDs
output "vlan_ids" {
  description = "All VLAN IDs created on this MX"
  value       = [for v in meraki_appliance_vlan.all : v.id]
}

# Map of VLAN ID => VLAN name
output "vlan_names" {
  description = "Map of VLAN IDs to VLAN names"
  value       = { for v in meraki_appliance_vlan.all : tostring(v.id) => v.name }
}

# List of VLAN subnets
output "vlan_subnets" {
  description = "List of VLAN subnets created on this MX"
  value       = [for v in meraki_appliance_vlan.all : v.subnet]
}

# Map of VLAN ID => subnet (useful for AutoVPN / routing lookups)
output "vlan_id_to_subnet" {
  description = "Map of VLAN ID to subnet CIDR"
  value       = { for v in meraki_appliance_vlan.all : tostring(v.id) => v.subnet }
}

output "static_routes" {
  value = meraki_appliance_static_route.all
}


# # Whether VLANs are enabled (bool)
# output "vlans_enabled" {
#   description = "Whether VLANs are enabled on this MX"
#   value       = try(meraki_appliance_vlans_settings.this[0].vlans_enabled, false)
# }

