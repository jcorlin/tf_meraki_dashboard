output "stack_ids" {
  value = { for k, r in meraki_networks_switch_stacks.this : k => r.id }
}

output "stack_members" {
  value = local.members_by_stack
}

output "stack_summary" {
  value = {
    for label, r in meraki_networks_switch_stacks.this :
    label => {
      id       = r.id
      name     = r.name
      members  = local.members_by_stack[label]
      has_l3   = try(var.stacks[label].l3 != null && length(var.stacks[label].l3.svis) > 0, false)
      svi_keys = try(keys(var.stacks[label].l3.svis), [])
    }
  }
}

output "svi_summary" {
  description = "All SVIs (default + non-default), keyed 'stack|vlan'"
  value = {
    for k, r in merge(
      meraki_networks_switch_stacks_routing_interfaces.svi_default,
      meraki_networks_switch_stacks_routing_interfaces.svi
    ) :
    k => {
      stack_label   = local.svis_all[k].stack_label
      vlan_id       = r.vlan_id
      name          = r.name
      ip            = r.interface_ip
      subnet        = r.subnet
      interface_id  = r.interface_id
      is_default    = contains(keys(local.svis_default), k)
    }
  }
}

