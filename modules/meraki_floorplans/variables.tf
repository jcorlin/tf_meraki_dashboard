
variable "network_id" {
  description = "Meraki Network ID where floorplans will be added."
  type        = string
}

variable "floorplans" {
  description = <<EOT
Map of floorplans to create, keyed by logical name.
Each value defines image path, corners, and optional metadata.

Example:
{
  "1st_floor" = {
    name         = "HQ 1st Floor"
    image_path   = "./floorplans/hq_1st.png"
    bl_lat       = 29.7385
    bl_lng       = -94.9910
    br_lat       = 29.7395
    br_lng       = -94.9895
    floor_number = 1
    device_tag   = "floor1"
  }
}
EOT

  type = map(object({
    name         = string
    image_path   = string
    floor_number = number
    bl_lat       = number
    bl_lng       = number
    br_lat       = number
    br_lng       = number
    device_tag   = optional(string)
  }))
}
