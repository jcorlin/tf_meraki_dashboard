variable "organization_id" {
  description = "Meraki organization ID"
  type        = string
}

variable "reference_network_id" {
  description = "Network ID from meraki_networks module"
  type        = string
}

variable "appliances" {
  type = object({ nodes = map(any) })
  default = { nodes = {} }
}

variable "switches" {
  type = object({ nodes = map(any) })
  default = { nodes = {} }
}

variable "wireless" {
  type = object({ nodes = map(any) })
  default = { nodes = {} }
}

variable "floorplan_tag_to_id" {
  description = "Tag→Floorplan ID map for this network (optional)"
  type        = map(string)
  default     = {}
}

variable "claim_pause_seconds" {
  description = "Delay per claim unit"
  type        = number
  default     = 2
}

variable "floorplan_tag_to_center" {
  description = "Map of device_tag → {lat,lng} from the floorplan center (optional)."
  type        = map(object({ lat = number, lng = number }))
  default     = {}
}