# Firewall for headless boxes; per-machine static addressing lives in the
# host file itself.
{
  networking.firewall = {
    enable = true;
    # Port 22 is open on the LAN only; nothing here is reachable from the
    # internet. Remote access goes over the tailnet.
    allowedTCPPorts = [ 22 ];

    # Accept connections *over* the tailnet. Anything arriving there is already
    # authenticated by WireGuard, so it skips the firewall entirely -- that is
    # what makes a dev server on 5173/3000/whatever reachable remotely without
    # punching a hole per port.
    trustedInterfaces = [ "tailscale0" ];

    # Strict reverse-path filtering drops return traffic when this machine
    # routes through an exit node. Harmless otherwise.
    checkReversePath = "loose";
  };
}
