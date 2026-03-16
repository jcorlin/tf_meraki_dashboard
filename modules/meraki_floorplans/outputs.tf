output "floorplan_ids" {
  value = { for k, v in meraki_network_floor_plan.this : k => v.id }
}

output "floorplan_numbers" {
  value = { for k, v in local.floorplans : k => try(v.floor_number, null) }
}

output "floorplan_tag_to_id" {
  value = {
    for k, v in local.floorplans :
    v.device_tag => meraki_network_floor_plan.this[k].id
    if can(v.device_tag) && v.device_tag != null
  }
}

output "floorplan_tag_to_center" {
  description = "Map of device_tag → {lat, lng} center coordinates for each floorplan."
  value = {
    for k, v in local.floorplans :
    v.device_tag => {
      lat = try(meraki_network_floor_plan.this[k].center_lat, null)
      lng = try(meraki_network_floor_plan.this[k].center_lng, null)
    }
  }
}
