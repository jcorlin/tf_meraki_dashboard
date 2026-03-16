output "reference_network_id" {
  description = "Network ID to be used for downstream resources."
  value       = local.reference_network_id
}

output "network_ids" {
  description = "Map of per-product network IDs (null if product not used)"
  value = {
    appliance = try(local.network_ids.appliance, null)
    switch    = try(local.network_ids.switch, null)
    wireless  = try(local.network_ids.wireless, null)
    combined  = try(local.network_ids.combined, null)
  }
}
