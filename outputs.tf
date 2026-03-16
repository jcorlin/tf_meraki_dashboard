# One structured, nested summary per network key in var.networks.
output "summary" {
  description = "Structured, per-network summary (core/appliances/switches/wireless), minimal duplication"
  value = {
    for k, n in var.networks :
    k => {
      core = {
        name        = n.name
        time_zone   = n.time_zone
        tags        = n.tags
        network_id  = module.dashboard_networks[k].network_ids
        # network_url = module.dashboard_networks[k].network_urls
        # devices     = module.dashboard_networks[k].claimed_serials
      }
      floorplans = {
        floorplan_tag_to_id = try(module.floorplans[k].floorplan_tag_to_id, [])
        floorplan_tag_to_center = try(module.floorplans[k].floorplan_tag_to_center, [])
      }
      appliances = (
        length(coalesce(n.appliances.l3, {})) > 0
        ? {
            # VLANs keyed by VLAN ID -> name
            vlans = try(module.mx_vlans[k].vlan_names, {})
          }
        : {}
      )

      switches = {
        # L2 port configs as a flat list of "serial:port" strings
        ports  = try(module.switch_l2[k].ports_configured, [])

        stacks = {
          members = try(module.switch_stacks[k].stack_members, {})
          # stack_summary contains: id, name, members, has_l3, svi_keys per stack label.
          summary = try(module.switch_stacks[k].stack_summary, {})
          svis    = try(module.switch_stacks[k].svi_summary, {})
        }
      }

      wireless = (
        length(try(n.wireless.nodes, {})) > 0
        ? { nodes = keys(n.wireless.nodes) }
        : {}
      )
    }
  }
}

