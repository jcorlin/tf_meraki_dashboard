variable "organization_id" {
  type        = string
}

variable "network_id" {
  type        = string
}

variable "mode" {
  type        = string
}

variable "routing_mode" {
  type = string
}

variable "subnets" {
  description = "AutoVPN subnet list for this network"
  type = list(object({
    local_subnet = string
    use_vpn      = bool
    nat = optional(object({
      enabled       = bool
      remote_subnet = optional(string)
    }))
  }))
  default = []
}

variable "hubs" {
  type    = list(object({
    hub_id            = string
    use_default_route = optional(bool)
  }))
  default = []
}

variable "hub_refs" {
  type    = list(object({
    name              = string
    use_default_route = optional(bool)
  }))
  default = []
}

