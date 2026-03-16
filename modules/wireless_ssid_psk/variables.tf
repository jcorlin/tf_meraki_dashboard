#############################################
# Variables for Meraki Wireless PSK SSID
#############################################

variable "network_id" {
  description = "Meraki network ID where this SSID will be created."
  type        = string
}

variable "ssid_name" {
  description = "Name of the SSID."
  type        = string
}

variable "psk" {
  description = "Pre-shared key for the SSID."
  type        = string
  sensitive   = true
}

variable "wpa_version" {
  description = "WPA version to use (e.g., 'wpa', 'wpa2', 'wpa3')."
  type        = string
  default     = "wpa2"
}

variable "vlan" {
  description = "VLAN ID to tag client traffic."
  type        = number
}

variable "ssid_number" {
  description = <<EOT
Numeric SSID slot number (0–14 depending on license).
If omitted, defaults to 0. This should be unique per network.
EOT
  type        = number
  default     = 0
}

variable "visible" {
  description = "Whether the SSID is visible to clients."
  type        = bool
  default     = true
}

variable "available_on_all_aps" {
  description = "Whether this SSID is available on all APs in the network."
  type        = bool
  default     = true
}
