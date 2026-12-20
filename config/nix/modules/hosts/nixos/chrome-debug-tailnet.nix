# Makes chrome-jofre's DevTools port (127.0.0.1:9222, see desktop/browsers.nix)
# reachable at <laptop-tailnet-ip>:9222 over the tailnet only, so agents on
# other machines (the `chrome-laptop` MCP server in config/opencode) can drive
# the everyday browser. tailscaled forwards the traffic itself, so no firewall
# port is opened.
#
# The port has no auth: any device on the tailnet gets full control of the
# logged-in browser. Laptop only, not the whole desktop layer, for that reason.
#
# Tailscale persists serve settings itself; ExecStop clears the forward when
# the unit stops or this file is removed.
{
  flake.modules.nixos."hosts/nixos" =
    { config, lib, ... }:
    let
      ts = lib.getExe config.services.tailscale.package;
    in
    {
      systemd.services.tailscale-serve-chrome-debug = {
        description = "Expose Chrome DevTools port 9222 on the tailnet";
        after = [ "tailscaled.service" ];
        wants = [ "tailscaled.service" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = "${ts} serve --bg --tcp 9222 tcp://127.0.0.1:9222";
          ExecStop = "${ts} serve --tcp 9222 off";
        };
      };
    };
}
