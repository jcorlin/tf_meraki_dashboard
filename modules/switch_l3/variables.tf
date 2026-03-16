variable "network_id" {
  description = "Meraki Network ID that contains these switches"
  type        = string
}

variable "switches" {
  description = <<EOT
Map of switch definitions keyed by device serial. Each node can optionally include an L3 block
that mirrors the stack L3 structure.

Example:
switches = {
  nodes = {
    "Q2ZP-2KGJ-2222" = {
      name  = "SWT-US-SFO12-MP1-RA04U36"
      ports = [ ... ]
      l3 = {
        default = {
          vlan            = 510
          default_gateway = "10.255.10.1"
        }
        svis = {
          510 = { name = "Transit", subnet = "10.255.10.0/24", ip = "10.255.10.5", dhcp = { mode = "disabled" } }
          10  = { name = "Users",   subnet = "10.10.20.0/24",  ip = "10.10.20.1", dhcp = { mode = "enabled", range = "10.10.20.50-10.10.20.200" } }
        }
      }
    }
  }
}
EOT
  type = object({
    nodes = map(object({
      name  = optional(string)
      stack = optional(string)
      ports = optional(list(any))
      # L3 per-switch (optional; mirror stack L3 shape)
      l3 = optional(object({
        default = object({
          vlan            = number
          default_gateway = string
        })
        svis = map(object({
          name   = string
          subnet = string
          ip     = string
          dhcp   = optional(object({
            mode  = string            # "enabled" | "disabled" | "relay" (relay not implemented here)
            range = optional(string)  # required when mode == "enabled"
          }))
        }))
      }))
    }))
  })
}
