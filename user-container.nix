# A user's own container, reached over their own tailnet. subnet must be unique
# among containers.
{
  name,
  subnet,
  user,
  # Host paths to share, as in containers.<name>.bindMounts.
  bindMounts ? { },
  # Extra NixOS modules for inside the container.
  modules ? [ ],
}:
{ config, lib, ... }:
let
  hostAddress = "10.233.${toString subnet}.1";

  ports = {
    transmission = config.services.transmission.settings.rpc-port;
    slskd = config.services.slskd.settings.web.port;
    lidarr = config.services.lidarr.settings.server.port;
    navidrome = config.services.navidrome.settings.Port;
  };
in
{
  # Otherwise it would bind the empty directories beneath unmounted datasets.
  # The host side of each mount: hostPath when it differs from the mount point.
  systemd.services."container@${name}".unitConfig.RequiresMountsFor = lib.mapAttrsToList (
    mountPoint: m: m.hostPath or mountPoint
  ) bindMounts;

  containers.${name} = {
    autoStart = true;
    # Own network stack, for its own tailscaled.
    privateNetwork = true;
    inherit hostAddress;
    localAddress = "10.233.${toString subnet}.2";
    enableTun = true;
    inherit bindMounts;

    config = {
      imports = [
        user
        (import ./host-proxy.nix { inherit hostAddress ports; })
      ]
      ++ modules;

      # Join the tailnet once with `sudo tailscale up`; the login persists in /var/lib/tailscale.
      services.tailscale = {
        enable = true;
        # Lets peers reach the container directly instead of through a relay.
        openFirewall = true;
      };

      # Reached over the tailnet only: the container has no public address.
      services.openssh = {
        enable = true;
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
        };
      };

      # The host's resolv.conf, copied at start, is empty when it boots before its DHCP lease.
      networking.useHostResolvConf = false;
      # Quad9 and Mullvad answer REFUSED to daddy's address.
      networking.nameservers = [
        "1.1.1.1"
        "1.0.0.1"
      ];

      users.mutableUsers = false;
      security.sudo.wheelNeedsPassword = false;

      system.stateVersion = "26.11";
    };
  };
}
