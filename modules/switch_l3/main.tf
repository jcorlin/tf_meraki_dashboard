locals {
  # Flatten all declared switch SVIs into a single map keyed "serial|vlan"
  svis_all = merge([
    for serial, sw in try(var.switches.nodes, {}) : (
      try(length(sw.l3.svis) > 0, false)
      ? {
          for vlan_id, svi_cfg in sw.l3.svis :
          "${serial}|${tostring(vlan_id)}" => {
            serial  = serial
            vlan_id = tonumber(vlan_id)
            cfg     = svi_cfg
          }
        }
      : {}
    )
  ]...)

  # Validation sets (operate directly on var.switches)
  switches_with_svis = [
    for serial, sw in try(var.switches.nodes, {}) :
    serial if try(length(sw.l3.svis) > 0, false)
  ]

  switches_missing_default = [
    for serial, sw in try(var.switches.nodes, {}) :
    serial
    if try(length(sw.l3.svis) > 0, false)
      && !(can(sw.l3.default) && can(sw.l3.default.vlan) && can(sw.l3.default.default_gateway))
  ]

  switches_default_vlan_not_in_svis = [
    for serial, sw in try(var.switches.nodes, {}) :
    serial
    if try(length(sw.l3.svis) > 0, false)
      && can(sw.l3.default.vlan)
      && !contains(try(keys(sw.l3.svis), []), tostring(sw.l3.default.vlan))
  ]

  # Precompute default keys: "serial|<vlan>"
  default_keys = toset([
    for serial, sw in try(var.switches.nodes, {}) :
    "${serial}|${tostring(sw.l3.default.vlan)}"
    if try(length(sw.l3.svis) > 0, false) && can(sw.l3.default.vlan)
  ])

  svis_default = {
    for k, v in local.svis_all :
    k => v
    if contains(local.default_keys, k)
  }

  svis_nondefault = {
    for k, v in local.svis_all :
    k => v
    if !contains(local.default_keys, k)
  }
}

# Hard validation—if a switch declares SVIs, it must have a valid default SVI present
resource "null_resource" "validate_switch_l3_defaults" {
  lifecycle {
    precondition {
      condition     = length(local.switches_missing_default) == 0
      error_message = "Switches with L3 SVIs must define l3.default { vlan, default_gateway }. Missing: ${join(", ", local.switches_missing_default)}"
    }
    precondition {
      condition     = length(local.switches_default_vlan_not_in_svis) == 0
      error_message = "l3.default.vlan must match a key in l3.svis. Violations: ${join(", ", local.switches_default_vlan_not_in_svis)}"
    }
  }
}

#############################################
# 1) DEFAULT SVI FIRST (requires default_gateway)
#############################################
resource "meraki_devices_switch_routing_interfaces" "svi_default" {
  for_each = local.svis_default

  serial        = each.value.serial
  name          = each.value.cfg.name
  subnet        = each.value.cfg.subnet
  interface_ip  = each.value.cfg.ip
  vlan_id       = each.value.vlan_id
  multicast_routing = "disabled"

  # IMPORTANT: use the user-provided default gateway (must be in the default SVI's subnet)
  default_gateway = var.switches.nodes[each.value.serial].l3.default.default_gateway

  depends_on = [null_resource.validate_switch_l3_defaults]
}

#############################################
# 2) NON-DEFAULT SVIs AFTER DEFAULT
#############################################
resource "meraki_devices_switch_routing_interfaces" "svi" {
  for_each = local.svis_nondefault

  serial        = each.value.serial
  name          = each.value.cfg.name
  subnet        = each.value.cfg.subnet
  interface_ip  = each.value.cfg.ip
  vlan_id       = each.value.vlan_id
  multicast_routing = "disabled"

  depends_on = [meraki_devices_switch_routing_interfaces.svi_default]
}

#############################################
# DHCP per-SVI when enabled
# Only create when dhcp.mode == "enabled" and a range is provided
#############################################
# locals {
#   dhcp_enabled = {
#     for k, v in local.svis_all :
#     k => {
#       serial  = v.serial
#       vlan_id = v.vlan_id
#       range   = try(v.cfg.dhcp.range, null)
#     }
#     if try(lower(v.cfg.dhcp.mode) == "enabled" && length(v.cfg.dhcp.range) > 0, false)
#   }
# }
#
# # Default SVI DHCP (if enabled)
# resource "meraki_devices_switch_routing_interfaces_dhcp" "dhcp_default" {
#   for_each = {
#     for k, v in local.dhcp_enabled :
#     k => v if contains(local.default_keys, k)
#   }
#
#   serial  = each.value.serial
#   vlan_id = each.value.vlan_id
#
#   dhcp_handling = "Run a DHCP server"
#   dhcp_lease_time = "86400"
#   dhcp_boot_options_enabled = false
#   dns_nameservers = "upstream_dns"
#   dhcp_boot_next_server = null
#   dhcp_boot_filename    = null
#   fixed_ip_assignments  = {}
#   dhcp_options = []
#   dhcp_relay_server_ips = []
#
#   # Basic pool range (start-end)
#   dhcp_lease_pool = [{
#     start = split("-", each.value.range)[0]
#     end   = split("-", each.value.range)[1]
#   }]
#
#   depends_on = [meraki_devices_switch_routing_interfaces.svi_default]
# }
#
# # Non-default SVI DHCP (if enabled)
# resource "meraki_devices_switch_routing_interfaces_dhcp" "dhcp" {
#   for_each = {
#     for k, v in local.dhcp_enabled :
#     k => v if !contains(local.default_keys, k)
#   }
#
#   serial  = each.value.serial
#   vlan_id = each.value.vlan_id
#
#   dhcp_handling = "Run a DHCP server"
#   dhcp_lease_time = "86400"
#   dhcp_boot_options_enabled = false
#   dns_nameservers = "upstream_dns"
#   dhcp_boot_next_server = null
#   dhcp_boot_filename    = null
#   fixed_ip_assignments  = {}
#   dhcp_options = []
#   dhcp_relay_server_ips = []
#
#   dhcp_lease_pool = [{
#     start = split("-", each.value.range)[0]
#     end   = split("-", each.value.range)[1]
#   }]
#
#   depends_on = [
#     meraki_devices_switch_routing_interfaces.svi_default,
#     meraki_devices_switch_routing_interfaces.svi
#   ]
# }
