locals {
  # Derive product types dynamically if not overridden
  derived_product_types = tolist(distinct(compact([
    length(var.appliances.nodes) > 0 ? "appliance" : null,
    length(var.switches.nodes)   > 0 ? "switch"    : null,
    length(var.wireless.nodes)   > 0 ? "wireless"  : null
  ])))

  product_types = (
    length(var.product_types_override) > 0
    ? var.product_types_override
    : local.derived_product_types
  )

  should_combine = length(local.product_types) > 1
}

#############################################
# Create networks
#############################################

resource "meraki_networks" "combined" {
  count = local.should_combine ? 1 : 0

  organization_id      = var.organization_id
  name                 = var.name
  time_zone            = var.time_zone
  tags                 = var.tags
  product_types        = local.product_types
  copy_from_network_id = var.base_network_ids.combined
}

resource "meraki_networks" "appliance" {
  count = (!local.should_combine && length(var.appliances.nodes) > 0) ? 1 : 0

  organization_id      = var.organization_id
  name                 = var.name
  time_zone            = var.time_zone
  tags                 = var.tags
  product_types        = ["appliance"]
  copy_from_network_id = var.base_network_ids.appliance
}

resource "meraki_networks" "switch" {
  count = (!local.should_combine && length(var.switches.nodes) > 0) ? 1 : 0

  organization_id      = var.organization_id
  name                 = var.name
  time_zone            = var.time_zone
  tags                 = var.tags
  product_types        = ["switch"]
  copy_from_network_id = var.base_network_ids.switch
}

resource "meraki_networks" "wireless" {
  count = (!local.should_combine && length(var.wireless.nodes) > 0) ? 1 : 0

  organization_id      = var.organization_id
  name                 = var.name
  time_zone            = var.time_zone
  tags                 = var.tags
  product_types        = ["wireless"]
  copy_from_network_id = var.base_network_ids.wireless
}

#############################################
# Reference network ID
#############################################
locals {
  network_ids = {
    appliance = one(meraki_networks.appliance[*].id)
    switch    = one(meraki_networks.switch[*].id)
    wireless  = one(meraki_networks.wireless[*].id)
    combined  = one(meraki_networks.combined[*].id)
  }

  reference_network_id = (
    local.should_combine
    ? local.network_ids.combined
    : coalesce(
        local.network_ids.appliance,
        local.network_ids.switch,
        local.network_ids.wireless
      )
  )
}
