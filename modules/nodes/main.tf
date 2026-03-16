locals {
  appliances_nodes = try(var.appliances.nodes, {})
  switches_nodes   = try(var.switches.nodes, {})
  wireless_nodes   = try(var.wireless.nodes, {})
  all_nodes        = merge(local.appliances_nodes, local.switches_nodes, local.wireless_nodes)
}

#############################################
# Claim all devices
#############################################
resource "meraki_network_device_claim" "unit" {
  for_each = { for ser, _ in local.all_nodes : ser => [ser] }

  network_id = var.reference_network_id

  serials = each.value

}

#############################################
# Sleep for claim settle time
#############################################
resource "time_sleep" "post_claim_settle" {
  create_duration = "${var.claim_pause_seconds}s"
  depends_on      = [meraki_network_device_claim.unit]
}

#############################################
# Update devices (name, tags, notes, floorplan)
#############################################
resource "meraki_device" "device" {
  for_each = local.all_nodes

  serial        = each.key
  name          = try(each.value.name, null)
  notes         = try(each.value.notes, null)
  tags          = try(each.value.tags, null)
  address       = try(each.value.address, null)
  floor_plan_id = (
    length(var.floorplan_tag_to_id) > 0 && try(each.value.floorplan_tag, null) != null
    ? lookup(var.floorplan_tag_to_id, each.value.floorplan_tag, null)
    : null
  )
  lat = (
    try(var.floorplan_tag_to_center[each.value.floorplan_tag].lat, null)
  )
  lng = (
    try(var.floorplan_tag_to_center[each.value.floorplan_tag].lng, null)
  )
  move_map_marker = true

  depends_on = [time_sleep.post_claim_settle]
}
