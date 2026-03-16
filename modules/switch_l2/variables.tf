variable "switches" {
  description = "Switch nodes keyed by serial; each may include `ports = [ ... ]`"
  type = object({
    nodes = map(object({
      name    = optional(string)
      stack   = optional(string)
      notes   = optional(string)
      tags    = optional(list(string))
      address = optional(string)

      ports = optional(list(object({
        port          = string                      # portId
        mode          = string                      # "access" | "trunk"
        catalyst_port = optional(string)
        access_vlan   = optional(number)            # for access
        native_vlan   = optional(number)            # for trunk
        allowed_vlans = optional(string)            # CSV/ranges: "10,20,30-40"
        enabled       = optional(bool, true)
        poe           = optional(bool)
        voice_vlan    = optional(number)
        stp_guard     = optional(string)            # e.g., "root","bpduguard" (if supported)
        name          = optional(string)            # port label
        tags          = optional(list(string))
      })), [])
    }))
  })
}

variable "pre_apply_pause_seconds" {
  type        = number
  default     = 0
  description = "Optional one-time pause before configuring ports (0 = disabled)"
}
