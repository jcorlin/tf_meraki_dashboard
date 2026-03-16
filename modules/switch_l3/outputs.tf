output "switch_svis_created" {
  description = "Keys of created SVIs in the form serial|vlan"
  value       = keys(local.svis_all)
}

output "switches_with_l3" {
  description = "Switch serials that declared L3 SVIs"
  value       = local.switches_with_svis
}
