#!/usr/bin/env python3
import argparse
import sys
from meraki import DashboardAPI

parser = argparse.ArgumentParser()
parser.add_argument("--network-id", required=True)
args = parser.parse_args()

# Initialize Dashboard API client (requires MERAKI_DASHBOARD_API_KEY in env)
dashboard = DashboardAPI(suppress_logging=True)

try:
    vlans = dashboard.appliance.getNetworkApplianceVlans(args.network_id)
except Exception as e:
    print(f"Error retrieving VLANs: {e}")
    sys.exit(1)

# Look explicitly for VLAN 1
vlan1 = next((v for v in vlans if str(v.get("id")) == "1"), None)

if not vlan1:
    print("VLAN 1 not found. Nothing to do.")
    sys.exit(0)

try:
    #dashboard.appliance.deleteNetworkApplianceVlan(args.network_id, "1")
    #print("Deleted VLAN 1 successfully.")
    dashboard.appliance.updateNetworkApplianceVlan(args.network_id, "1", name="DEFAULT SVI - DO NOT USE")
    print("Updated VLAN 1 successfully.")
except Exception as e:
    print(f"Failed to delete VLAN 1: {e}")
    sys.exit(1)
