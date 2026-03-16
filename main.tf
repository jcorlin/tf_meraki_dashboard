

locals {
  # update with your 'base' networks. These can be used to copy things like Network Wide > Settings during network creation. 
  base_network_ids = {
    combined      = "L_1234"
    appliance     = "N_2345" # appliance net - VLANs enabled
    switch        = "N_3456"
    wireless      = "N_4567"
  }
}


#############################################
# Create floorplans per network (if present)
#############################################
module "dashboard_networks" {
  for_each = var.networks

  source          = "./modules/networks"
  organization_id = var.organization_id
  name            = each.value.name
  time_zone       = each.value.time_zone
  tags            = each.value.tags
  base_network_ids = local.base_network_ids
  appliances      = each.value.appliances
  switches        = each.value.switches
  wireless        = each.value.wireless
}

module "floorplans" {
  # only include networks that have non-empty floorplans
  for_each = {
    for k, v in var.networks :
    k => v
    if try(length(v.floorplans), 0) > 0
  }

  source     = "./modules/meraki_floorplans"
  network_id = module.dashboard_networks[each.key].reference_network_id
  floorplans = each.value.floorplans
}


resource "time_sleep" "after_claim" {
  create_duration = var.meraki_claim_settle_delay
  depends_on      = [module.dashboard_networks]
}

module "nodes" {
  for_each = var.networks

  source              = "./modules/nodes"
  organization_id     = var.organization_id
  reference_network_id = module.dashboard_networks[each.key].reference_network_id

  appliances = each.value.appliances
  switches   = each.value.switches
  wireless   = each.value.wireless

  floorplan_tag_to_id = try(module.floorplans[each.key].floorplan_tag_to_id, {})
  floorplan_tag_to_center  = try(module.floorplans[each.key].floorplan_tag_to_center, {})

}

module "switch_l2" {
  source   = "./modules/switch_l2"
  for_each = var.networks

  switches = try(each.value.switches, { nodes = {} })
  depends_on      = [time_sleep.after_claim]

}

module "switch_l3" {
  source = "./modules/switch_l3"

  for_each   = var.networks
  network_id = module.dashboard_networks[each.key].network_ids.switch

  switches = {
    nodes = try(module.dashboard_networks[each.key].standalone_switches_nodes, {})
  }
}


# #############################################
# # Switch stacks for ALL networks (loop)
# #############################################
module "switch_stacks" {
  source   = "./modules/switch_stacks"
  for_each = var.networks

  organization_id = var.organization_id
  network_id      = module.dashboard_networks[each.key].network_ids.switch

  switch_nodes = try(each.value.switches.nodes, {})
  stacks       = try(each.value.stacks, {})

  depends_on      = [module.dashboard_networks]

}

# #############################################
# # Appliance VLANs for ALL networks (loop)
# #############################################
module "mx_vlans" {
  source   = "./modules/appliance_l3"
  for_each = {
    for k, n in var.networks :
    k => n
    if n.appliances.l3 != null && length(n.appliances.l3) > 0
  }

  network_id = module.dashboard_networks[each.key].network_ids.combined
  vlans      = try(each.value.appliances.l3, {})
  //mx_mode    = try(each.value.appliances.mx_mode, null)
  static_routes = try(each.value.appliances.static_routes, {})

  enable_vlans = true

  depends_on      = [module.dashboard_networks]

}


#############################################
# AutoVPN Configuration
#############################################

# Parse inputs cleanly from var.networks
locals {
  autovpn_inputs = {
    for k, n in var.networks :
    k => {
      autovpn       = n.appliances.autovpn
      routing_mode  = try(n.appliances.routing_mode, "routed")
      l3            = try(n.appliances.l3, {})
      static_routes = try(n.appliances.static_routes, {})
    }
    if try(n.appliances.autovpn, null) != null
  }

  # Build subnets list from SVIs and (future) static routes
  autovpn_subnets = {
    for k, v in local.autovpn_inputs :
    k => flatten([
      # SVIs
      [
        for vid, svi in v.l3 : {
          local_subnet = svi.subnet
          use_vpn      = try(svi.in_vpn, true)
        }
      ],
      # Static routes (optional, default to not in VPN unless flagged)
      v.static_routes == null ? [] : [
        for rid, r in v.static_routes : {
          local_subnet = r.subnet
          use_vpn      = try(r.in_vpn, false)
        }
      ]
    ])
  }
}

#############################################cd
# Group networks by routing_mode
#############################################
locals {
  autovpn_concentrators = {
    for k, v in local.autovpn_inputs :
    k => v if v.routing_mode == "passthrough"
  }

  autovpn_routed = {
    for k, v in local.autovpn_inputs :
    k => v if v.routing_mode == "routed"
  }
}

#############################################
# AutoVPN for concentrators (run first)
#############################################
module "autovpn_concentrators" {
  source   = "./modules/appliance_autovpn"
  for_each = local.autovpn_concentrators

  organization_id = var.organization_id
  network_id      = module.dashboard_networks[each.key].reference_network_id
  routing_mode    = each.value.routing_mode
  mode            = each.value.autovpn.mode

  # Concentrators don't expose VLANs; pass explicit empty list
  subnets = []

  hub_refs   = try(each.value.autovpn.hub_refs, [])
  depends_on = [module.mx_vlans]
}

#############################################
# AutoVPN for routed MX (run after concentrators)
#############################################
module "autovpn_routed" {
  source   = "./modules/appliance_autovpn"
  for_each = local.autovpn_routed

  organization_id = var.organization_id
  network_id      = module.dashboard_networks[each.key].reference_network_id
  routing_mode    = each.value.routing_mode
  mode            = each.value.autovpn.mode

  # Always use parsed subnets from vars (SVIs + static_routes)
  subnets = local.autovpn_subnets[each.key]

  hub_refs   = try(each.value.autovpn.hub_refs, [])

  # Explicit dependency so routed networks wait for concentrators
  depends_on = [module.autovpn_concentrators]
}


module "ssid_psk" {
  source     = "./modules/wireless_ssid_psk"
  network_id = module.dashboard_networks["lab-core"].reference_network_id

  ssid_name   = "WiFi-v10"
  psk         = "Meraki123"
  wpa_version = "wpa"
  vlan        = 50
  ssid_number = 1
}
