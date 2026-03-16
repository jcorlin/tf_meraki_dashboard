#!/usr/bin/env python3
import os
import sys
import meraki

def reset_switch_ports(serial: str):
    api_key = os.environ.get("MERAKI_DASHBOARD_API_KEY")
    if not api_key:
        print("ERROR: MERAKI_DASHBOARD_API_KEY not set")
        sys.exit(1)

    dashboard = meraki.DashboardAPI(api_key, suppress_logging=True)

    try:
        ports = dashboard.switch.getDeviceSwitchPorts(serial)
    except Exception as e:
        print(f"ERROR: Unable to fetch ports for {serial}: {e}")
        sys.exit(1)

    # for port in ports:
    for port in ports[0:4]:
        port_id = port["portId"]

        # Build default payload
        update_payload = {
            "type": "trunk",
            "vlan": 1,                # native VLAN
            "allowedVlans": "1-255",  # broad default
        }

        try:
            dashboard.switch.updateDeviceSwitchPort(serial, port_id, **update_payload)
            print(f"[OK] {serial} port {port_id} reset to trunk native vlan 1, allowed 1-255")
        except Exception as e:
            print(f"[FAIL] {serial} port {port_id}: {e}")

def main():
    if len(sys.argv) < 2:
        print("Usage: default_switchport_vlans.py <switch_serial>")
        sys.exit(1)

    serial = sys.argv[1]
    reset_switch_ports(serial)

if __name__ == "__main__":
    main()
