output "ssid_name" {
  description = "Name of the SSID created."
  value       = meraki_wireless_ssid.this.name
}

output "ssid_number" {
  description = "SSID slot number used."
  value       = meraki_wireless_ssid.this.number
}


