variable "network_id" {
  description = "Meraki network ID (MX network)"
  type        = string
}

# variable "mx_mode" {
#   description = "Operating mode for the MX (routed|concentrator)"
#   type        = string
# }

# Map keyed by VLAN ID (number or string), values describe the VLAN
# Example:
# vlans = {
#   510 = { name = "Transit", subnet = "10.255.10.0/24", ip = "10.255.10.5", dhcp = { mode = "disabled" } }
#   10  = { name = "Users",   subnet = "10.10.10.0/24",  ip = "10.10.10.1", dhcp = { mode = "enabled", range = "10.10.10.50-10.10.10.200" } }
# }
variable "vlans" {
  description = "VLAN definitions keyed by VLAN ID"
  type = map(object({
    name   = string
    subnet = string
    ip     = string
    dhcp = object({
      mode  = string           # "enabled" | "disabled" | "relay"
      range = optional(string) # start-end (NOTE: scope ranges may require a separate DHCP resource in some provider versions)
    })
  }))
}

variable "static_routes" {
  description = "Static routes for MX appliances"
  type = map(object({
    name        = string
    subnet      = string
    gateway_ip  = string
    active      = optional(bool, true)
    in_vpn      = optional(bool, false)
  }))
  default = {}
}

variable "enable_vlans" {
  type        = bool
  default     = true
  description = "Enable VLANs on this network before managing individual VLANs"
}
