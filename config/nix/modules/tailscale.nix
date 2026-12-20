# Every machine joins the same tailnet, so `ssh jofre@server` and
# `http://server:5173` work from any network -- no port forwarding, no
# public IP, fine behind CGNAT. Enrol once per machine, by hand, after the
# first rebuild:
#   sudo tailscale up
# The daemon just idles until then, so this is harmless on machines that
# never join.
{
  services.tailscale = {
    enable = true;
    openFirewall = true; # UDP 41641, for direct peer connections instead of relaying
  };

  # MagicDNS names (`server.<tailnet>.ts.net`, which `tailscale serve`
  # answers on) resolve only if tailscaled can register its resolver. Without
  # resolved it rewrites /etc/resolv.conf itself and loses to whatever else
  # manages that file; with it, only tailnet names go to 100.100.100.100.
  services.resolved.enable = true;
}
