locals {
  # Flatten switches.nodes[*].ports to a map key => payload
  # key looks like "Q2ZP-JC5J-R3TS:1"
  port_items = flatten([
    for serial, node in try(var.switches.nodes, {}) : [
      for p in try(node.ports, []) : {
        key    = "${serial}:${p.port}"
        serial = serial
        cfg    = p
      }
    ]
  ])

  ports_by_key = {
    for it in local.port_items : it.key => it
  }
  # Compute the correct 'vlan' value per port: access -> access_vlan, trunk -> native_vlan
  vlan_by_key = {
    for k, it in local.ports_by_key :
    k => (
      lower(try(it.cfg.mode, "")) == "trunk"
      ? try(it.cfg.native_vlan, null)
      : try(it.cfg.access_vlan, null)
    )
  }

  # Only send allowed_vlans on trunks; only send voice_vlan on access
  allowed_vlans_by_key = {
    for k, it in local.ports_by_key :
    k => (lower(try(it.cfg.mode, "")) == "trunk" ? try(it.cfg.allowed_vlans, null) : null)
  }
  voice_vlan_by_key = {
    for k, it in local.ports_by_key :
    k => (lower(try(it.cfg.mode, "")) == "access" ? try(it.cfg.voice_vlan, null) : null)
  }
}

# Optional one-time pause before touching ports (helps on very large configs)
resource "time_sleep" "preamble" {
  count           = var.pre_apply_pause_seconds > 0 ? 1 : 0
  create_duration = "${var.pre_apply_pause_seconds}s"
}

# Reset all switch ports on every claimed switch node
resource "null_resource" "default_switchport_vlans" {
  for_each = var.switches.nodes

  # make sure this only runs the first time
  triggers = {
    serial = each.key
  }

  provisioner "local-exec" {
    command = "${path.cwd}/.venv/bin/python ${path.cwd}/custom/default_switchport_vlans.py ${each.key}"
  }

  depends_on = [
    time_sleep.preamble
  ]
}

resource "meraki_switch_port" "this" {
  for_each = local.ports_by_key

  serial  = each.value.serial
  port_id = tostring(each.value.cfg.port)

  type          = lower(each.value.cfg.mode)
  vlan          = local.vlan_by_key[each.key]
  allowed_vlans = local.allowed_vlans_by_key[each.key]
  voice_vlan    = local.voice_vlan_by_key[each.key]

  enabled     = try(each.value.cfg.enabled, true)
  poe_enabled = try(each.value.cfg.poe, null)

  name       = try(each.value.cfg.name, null)
  tags       = try(each.value.cfg.tags, null)
  stp_guard  = try(each.value.cfg.stp_guard, null)

  depends_on = [time_sleep.preamble]

  # # TODO: file git issue, remove when fixed
  # lifecycle {
  #   ignore_changes = [link_negotiation_capabilities]
  # }
}