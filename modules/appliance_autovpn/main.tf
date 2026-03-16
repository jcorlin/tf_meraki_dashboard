resource "meraki_appliance_settings" "this" {
  network_id        = var.network_id
  deployment_mode   = lower(var.routing_mode)
}

# Query org networks only if hub_refs are used
data "meraki_networks" "all" {
  count           = length(var.hub_refs) > 0 ? 1 : 0
  organization_id = var.organization_id
  # per_page        = -1
}

locals {
  all_network_items = length(var.hub_refs) > 0 ? try(data.meraki_networks.all[0].items, []) : []

  by_name = {
    for n in local.all_network_items :
    lower(n.name) => n.id
  }

  hubs_from_names = [
    for h in var.hub_refs : {
      hub_id            = lookup(local.by_name, lower(h.name), null)
      use_default_route = try(h.use_default_route, null)
    }
  ]

  hubs_final = length(var.hub_refs) > 0 ? local.hubs_from_names : var.hubs

  missing_hubs = [
    for h in var.hub_refs : h.name
    if !contains(keys(local.by_name), lower(h.name))
  ]
}

resource "meraki_appliance_site_to_site_vpn" "this" {
  network_id = var.network_id
  mode       = lower(var.mode)

  subnets = var.subnets

  hubs = lower(var.mode) == "spoke" ? local.hubs_final : []

  lifecycle {
    precondition {
      condition     = length(local.missing_hubs) == 0
      error_message = "Unknown hub name(s): ${join(", ", local.missing_hubs)}"
    }
  }
}
