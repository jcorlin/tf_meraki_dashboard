// variables.tf
variable "organization_id" {
  description = "Meraki org ID to create networks in"
  type        = string
}

variable "meraki_claim_settle_delay" {
  type        = string
  description = "Wait time after claiming/moving devices into a network before config calls."
  default     = "15s"
}

variable "networks" {
  type = map(object({
    name      = string
    time_zone = string
    tags      = list(string)

    floorplans  = optional(map(object({
      name         = string
      image_path   = string
      floor_number = number
      bl_lat       = number
      bl_lng       = number
      br_lat       = number
      br_lng       = number
      device_tag   = string
    })))

    appliances = object({
      nodes = map(object({
        name  = optional(string)
        notes = optional(string)
        floorplan_tag = optional(string)
      }))
      routing_mode = optional(string)
      # l3 = optional(map(object({
      #   name   = string
      #   subnet = string
      #   ip     = string
      #   in_vpn = optional(bool, true)
      #   dhcp = object({
      #     mode  = string
      #     range = optional(string)
      #   })
      # })), {})
      l3 = optional(map(object({
        name   = string
        subnet = string
        ip     = string
        in_vpn = optional(bool, true)
        dhcp = object({
          mode  = string
          range = optional(string)
        })
      })))
      static_routes = optional(map(object({
        name        = string
        subnet      = string
        gateway_ip  = string
        active      = optional(bool, true)
        in_vpn      = optional(bool, false)
      })))


      autovpn = optional(object({
        mode = string
        hub_refs = optional(list(object({
          name              = string
          use_default_route = optional(bool, false)
        })), [])
      }))
    })


    switches = object({
      nodes = map(object({
        name  = optional(string)
        floorplan_tag = optional(string)
        stack = optional(string)
        ports = optional(list(object({
          port          = string
          mode          = string
          catalyst_port = optional(string)
          access_vlan   = optional(number)
          native_vlan   = optional(number)
          allowed_vlans = optional(string)
          enabled       = optional(bool, true)
          poe           = optional(bool)
          voice_vlan    = optional(number)
          stp_guard     = optional(string)
          name          = optional(string)
          tags          = optional(list(string))
        })), [])
      }))
    })

    wireless = object({
      nodes = map(object({
        name = optional(string)
        floorplan_tag = optional(string)

      }))
    })

    stacks = optional(map(object({
      l3 = optional(object({
        default = optional(object({
          vlan            = number
          default_gateway = string
        }))

        svis = map(object({
          name   = string
          subnet = string
          ip     = string
          dhcp = optional(object({
            mode   = string
            range  = optional(string)
            dns    = optional(list(string))
          }), { mode = "disabled" })
        }))
      }))
    })))
  }))
}
