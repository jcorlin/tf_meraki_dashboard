terraform {
  required_providers {
    meraki = { source = "CiscoDevNet/meraki" }
    time   = { source = "hashicorp/time" } # only if you decide to add pacing later
  }
}
