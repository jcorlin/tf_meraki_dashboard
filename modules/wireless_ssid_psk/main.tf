#############################################
# Meraki Wireless PSK SSID
#############################################

resource "meraki_wireless_ssid" "this" {
  network_id = var.network_id
  number     = var.ssid_number

  name             = var.ssid_name
  enabled          = true
  auth_mode        = "psk"
  encryption_mode  = var.wpa_version
  ip_assignment_mode    = "Bridge mode"
  use_vlan_tagging = true
  default_vlan_id  = var.vlan

  # WPA2/WPA3-PSK auth
  psk = var.psk

  visible              = var.visible
  available_on_all_aps = var.available_on_all_aps
}

