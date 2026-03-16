locals {
  floorplans = var.floorplans == null ? {} : var.floorplans
}


resource "meraki_network_floor_plan" "this" {

  for_each = var.floorplans
  network_id     = var.network_id
  name           = each.value.name
  image_contents = filebase64(each.value.image_path)
  floor_number = try(each.value.floor_number, null)

  bottom_left_corner_lat = each.value.bl_lat # bottom left
  bottom_left_corner_lng = each.value.bl_lng # bottom left

  bottom_right_corner_lat = each.value.br_lat # bottom right
  bottom_right_corner_lng = each.value.br_lng # bottom right


  # bottom_left_corner = {
  #   lat = each.value.bl_lat # bottom left
  #   lng = each.value.bl_lng # bottom left
  # }

  # bottom_right_corner = {
  #   lat = each.value.br_lat # bottom right
  #   lng = each.value.br_lng # bottom right
  # }


  # lifecycle {
  #   ignore_changes = all
  # }

}
