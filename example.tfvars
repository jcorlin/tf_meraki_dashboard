organization_id = "3781897787084374078"

#############################################
# MAIN NETWORKS BLOCK
#############################################
networks = {

  #############################################
  # MAIN POD NETWORK - CORE
  #############################################
  us-sfo-mp1-core = {
    name      = "US-SFO12-CORE"
    time_zone = "America/Chicago"
    tags      = ["pod", "us-sfo-mp1"]

    #############################################
    # SECURITY APPLIANCE
    #############################################
    appliances = {
      nodes = {
        #############################################
        # Appliance Node
        #############################################
        "Q2JN-1111-2222" = {
          name  = "SEC-US-SITE1-CORE1"
          notes = "Terraform was here."
        }
      }
      l3 = {
        510 = { name = "Transit", subnet = "10.255.10.0/24", ip = "10.255.10.1", dhcp = { mode = "disabled" } }
        10  = { name = "DATA10",   subnet = "10.10.10.0/24", ip = "10.10.10.1", dhcp = { mode = "enabled", range = "10.10.10.50-10.10.10.200" } }
      }
    }

    #############################################
    # SWITCH
    #############################################
    switches = {
      nodes = {
        "Q2ZP-2222-3333" = {
          name  = "SWT-US-SITE1-RA04U36"
          stack = "STK-US-SITE1-CCS1"
          ports = [
            { port = 1, mode = "access", access_vlan = 10, enabled = true, name = "testing-acc" },
            { port = 2, mode = "trunk", native_vlan = 10, allowed_vlans = "10,20", name = "testing-tr" }
          ]
        }
        "Q2ZP-3333-4444" = {
          name  = "SWT-US-SITE1-RA04U35"
          stack = "STK-US-SITE1-CCS1"
          ports = [
            { port = 1, mode = "access", access_vlan = 10, enabled = true, name = "testing-acc" }
          ]
        }
        "Q2ZP-4444-5555" = {
          name  = "SWT-US-SITE1-RA04U34"
          ports = [
            { port = 1, mode = "access", access_vlan = 10, enabled = true, name = "testing2-acc" },
            { port = 2, mode = "trunk", native_vlan = 105, allowed_vlans = "2-99", name = "testing-tr-broken" }
          ]
        }
      }
    }


    #############################################
    # STACKS
    #############################################
    stacks = {
      STK-US-SITE1-CCS1 = {
        l3 = {
          default = {
            vlan            = 510
            default_gateway = "10.255.10.1"
          }
          svis = {
            510 = {
              name   = "Transit"
              subnet = "10.255.10.0/24"
              ip     = "10.255.10.5"
              dhcp   = { mode = "disabled" }
            }
            10 = {
              name   = "Users"
              subnet = "10.10.20.0/24"
              ip     = "10.10.20.1"
              dhcp   = { mode = "enabled", range = "10.10.20.50-10.10.20.200" }
            }
          }
        }
      }
    }

    #############################################
    # WIRELESS
    #############################################
    wireless = {
      nodes = {
        "Q2DD-5555-6666" = { name  = "WAP-US-SITE1-CORE" }
      }
    }

  }

  #############################################
  # SECOND POD NETWORK - SWT2 (2 member stack)
  #############################################
  us-sfo-mp1-swt2 = {
    name      = "US-SITE1-SWT2"
    time_zone = "America/Chicago"
    tags      = ["pod", "us-sfo-mp1"]

    appliances = { nodes = {} }
    switches = {
      nodes = {
        "Q2ZP-6666-7777" = { name  = "SWT-US-SITE1-RA04U26", stack = null, ports = [] }
        "Q2ZP-7777-8888" = { name  = "SWT-US-SITE1-RA04U27", stack = null, ports = [] }
      }
    }
    wireless = { nodes = {} }
    stacks = {}
  }
}


