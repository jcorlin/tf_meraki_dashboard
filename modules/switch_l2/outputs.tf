output "ports_configured" {
  value = keys(local.ports_by_key)
}
