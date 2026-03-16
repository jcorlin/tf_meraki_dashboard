variable "organization_id" {
  description = "Meraki organization ID (not strictly required to create stacks but useful for validations/logging)"
  type        = string
}

variable "network_id" {
  description = "Meraki network ID where stacks will be created"
  type        = string
}

# Map of switch serial => { name?, stack?, ports? }
variable "switch_nodes" {
  description = "Switch inventory for the target network (serial -> object with optional stack label)"
  type = map(object({
    name  = optional(string)
    stack = optional(string)
    ports = optional(list(object({    # carried through for convenience; not used here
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
}


variable "stacks" {
  description = "Map of stack label => config (l3.svis required if l3 present)"
  type = map(object({
    l3 = optional(object({
      # Declare which VLAN is the default route SVI + the default gateway IP
      default = optional(object({
        vlan            = number          # e.g., 10
        default_gateway = string          # e.g., "10.10.10.254"
      }))

      svis = map(object({
        name   = string
        subnet = string
        ip     = string
        dhcp = optional(object({
          mode  = string
          range = optional(string)
          dns   = optional(list(string))
        }), { mode = "disabled" })
      }))
    }))
  }))
  default = {}
}

