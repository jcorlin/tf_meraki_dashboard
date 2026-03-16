# terraform {
#   required_version = ">= 1.5.0"
#   required_providers {
#     meraki = {
#       source  = "cisco-open/meraki"
#       version = "1.1.8-beta"
#     }
#   }
# }

############################################
# Derive stacks from switch node labels
############################################
locals {
  # 1) Collect all stack labels referenced by switches
  all_stack_labels = distinct([
    for serial, n in var.switch_nodes :
    n.stack if try(n.stack, null) != null
  ])

  # 2) Map stack label => list of switch serials that reference it
  members_by_stack = {
    for label in local.all_stack_labels :
    label => [
      for serial, n in var.switch_nodes :
      serial if try(n.stack, null) == label
    ]
  }

  # 3) Only create stacks that:
  #    - exist in var.stacks (config provided), AND
  #    - have at least 2 members
  effective_stacks = {
    for label, cfg in var.stacks :
    label => cfg
    if contains(keys(local.members_by_stack), label) && length(local.members_by_stack[label]) >= 2
  }

  # Diagnostics (optional)
  referenced_not_defined = [
    for label in local.all_stack_labels :
    label if !contains(keys(var.stacks), label)
  ]
  defined_insufficient_members = [
    for label, _ in var.stacks :
    label if !contains(keys(local.members_by_stack), label) || length(lookup(local.members_by_stack, label, [])) < 2
  ]
}

#quick hints in plan
resource "null_resource" "stack_reference_hints" {
  triggers = {
    referenced_not_defined       = join(",", local.referenced_not_defined)
    defined_insufficient_members = join(",", local.defined_insufficient_members)
  }
}

############################################
# Create switch stacks
############################################
resource "meraki_networks_switch_stacks" "this" {
  for_each   = local.effective_stacks
  network_id = var.network_id
  name       = each.key
  serials    = local.members_by_stack[each.key]
}

############################################
# L3 SVIs — robust validation & ordering
############################################
# Build all SVIs declared (keyed "stack|vlan")
############################################
# L3 SVIs — simple, robust validation & ordering
############################################
locals {
  # 1) Build all SVIs declared (keyed "stack|vlan") — straight from var.stacks
  svis_all = merge([
    for stack_label, stack_cfg in var.stacks : (
      try(length(stack_cfg.l3.svis) > 0, false)
      ? {
          for vlan_id, svi_cfg in stack_cfg.l3.svis :
          "${stack_label}|${tostring(vlan_id)}" => {
            stack_label = stack_label
            vlan_id     = tonumber(vlan_id)
            cfg         = svi_cfg
          }
        }
      : {}
    )
  ]...)

  # 2) Validation — compute violations directly from var.stacks (no cross-local indexing)
  stacks_with_svis = [
    for label, cfg in var.stacks :
    label if try(length(cfg.l3.svis) > 0, false)
  ]

  stacks_missing_default = [
    for label, cfg in var.stacks :
    label
    if try(length(cfg.l3.svis) > 0, false)
      && !(can(cfg.l3.default) && can(cfg.l3.default.vlan) && can(cfg.l3.default.default_gateway))
  ]

  stacks_default_vlan_not_in_svis = [
    for label, cfg in var.stacks :
    label
    if try(length(cfg.l3.svis) > 0, false)
      && can(cfg.l3.default.vlan)
      && !contains(try(keys(cfg.l3.svis), []), tostring(cfg.l3.default.vlan))
  ]

  # 3) Split: default vs non-default using a precomputed set of default keys
  default_keys = toset([
    for label, cfg in var.stacks :
    "${label}|${tostring(cfg.l3.default.vlan)}"
    if try(length(cfg.l3.svis) > 0, false) && can(cfg.l3.default.vlan)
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

# Hard validation: if a stack declares SVIs, it must have a valid default SVI VLAN present
resource "null_resource" "validate_l3_defaults" {
  lifecycle {
    precondition {
      condition     = length(local.stacks_missing_default) == 0
      error_message = "Stacks with L3 SVIs must define l3.default { vlan, default_gateway }. Missing: ${join(", ", local.stacks_missing_default)}"
    }
    precondition {
      condition     = length(local.stacks_default_vlan_not_in_svis) == 0
      error_message = "l3.default.vlan must match a key in l3.svis. Violations: ${join(", ", local.stacks_default_vlan_not_in_svis)}"
    }
  }
}

# # TEMP debug to see exactly what TF sees — remove after one plan
# resource "null_resource" "debug_dump" {
#   triggers = {
#     stacks                 = jsonencode(var.stacks)
#     svis_all_keys          = join(",", keys(local.svis_all))
#     default_keys           = join(",", tolist(local.default_keys))
#     stacks_with_svis       = join(",", local.stacks_with_svis)
#     stacks_missing_default = join(",", local.stacks_missing_default)
#     stacks_default_vlan_not_in_svis = join(",", local.stacks_default_vlan_not_in_svis)
#   }
# }

# 1) Create DEFAULT SVI FIRST (requires default_gateway per Meraki)
resource "meraki_networks_switch_stacks_routing_interfaces" "svi_default" {
  for_each        = local.svis_default
  network_id      = var.network_id
  switch_stack_id = meraki_networks_switch_stacks.this[each.value.stack_label].id

  name           = each.value.cfg.name
  subnet         = each.value.cfg.subnet
  interface_ip   = each.value.cfg.ip
  vlan_id        = each.value.vlan_id
  multicast_routing = "disabled"

  # IMPORTANT: use the user-provided default gateway (must be in the default SVI's subnet)
  default_gateway = var.stacks[each.value.stack_label].l3.default.default_gateway

  depends_on = [
    meraki_networks_switch_stacks.this,
    null_resource.validate_l3_defaults
  ]
}

# 2) Create remaining SVIs AFTER default
resource "meraki_networks_switch_stacks_routing_interfaces" "svi" {
  for_each        = local.svis_nondefault
  network_id      = var.network_id
  switch_stack_id = meraki_networks_switch_stacks.this[each.value.stack_label].id

  name           = each.value.cfg.name
  subnet         = each.value.cfg.subnet
  interface_ip   = each.value.cfg.ip
  vlan_id        = each.value.vlan_id
  multicast_routing = "disabled"

  depends_on = [meraki_networks_switch_stacks_routing_interfaces.svi_default]
}
