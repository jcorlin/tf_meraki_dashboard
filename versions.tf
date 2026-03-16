terraform {
  required_version = ">= 1.0"

  required_providers {
    meraki = {
      source  = "cisco-open/meraki"
      version = "1.2.4-beta"
    }
    meraki-devnet = {
      source = "CiscoDevNet/meraki"
      version = "1.7.1"
    }
  }
}