variable "organization_id" {
  description = "Meraki org ID"
  type        = string
}

variable "name" {
  description = "Network name"
  type        = string
}

variable "time_zone" {
  description = "Network time zone (e.g., America/Chicago)"
  type        = string
}

variable "tags" {
  description = "Network tags"
  type        = list(string)
  default     = []
}

variable "product_types_override" {
  description = "Optional product types override (e.g., [\"appliance\",\"switch\",\"wireless\"])"
  type        = list(string)
  default     = []
}

variable "base_network_ids" {
  description = "Map of base network IDs to use for cloning"
  type        = map(string)
}

variable "appliances" {
  description = "Appliance node list for product-type inference"
  type        = object({ nodes = map(any) })
  default     = { nodes = {} }
}

variable "switches" {
  description = "Switch node list for product-type inference"
  type        = object({ nodes = map(any) })
  default     = { nodes = {} }
}

variable "wireless" {
  description = "Wireless node list for product-type inference"
  type        = object({ nodes = map(any) })
  default     = { nodes = {} }
}
