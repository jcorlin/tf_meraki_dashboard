output "claimed_serials" {
  description = "List of all claimed serials"
  value       = tolist(keys(local.all_nodes))
}
