{ etrobert-setup }:
{ config, ... }:
let
  inherit (config.containers.peira) localAddress;
  inherit (etrobert-setup.nixosConfigurations.peira.config) ports;
  proxy = port: /* caddy */ "reverse_proxy ${localAddress}:${toString port}";
in
{
  containers.peira = {
    autoStart = true;
    flake = "github:etrobert/setup/deploy#peira";
    # The first start builds the system from the flake.
    timeoutStartSec = "30min";
    # Own network stack, for its own tailscaled.
    privateNetwork = true;
    hostAddress = "10.233.1.1";
    localAddress = "10.233.1.2";
    enableTun = true;
    # One mount for torrents and media, as hardlinks can't cross mounts.
    bindMounts."/storage/data".isReadOnly = false;
  };

  # Radarr and Sonarr create their libraries in it as soft, but /storage/data is root's.
  systemd.tmpfiles.settings.media."/storage/data/media".d = {
    user = "soft";
    group = "users";
  };

  networking.nat = {
    enable = true;
    internalInterfaces = [ "ve-+" ];
    externalInterface = "eno3";
  };

  services.caddy.virtualHosts = {
    "dav.etiennerobert.com".extraConfig = proxy ports.radicale;
    "ntfy.etiennerobert.com".extraConfig = proxy ports.ntfy;
    "www.ladiablerietattoo.com".extraConfig = proxy ports.diablerie;
    "ladiablerietattoo.com".extraConfig = /* caddy */ ''
      redir https://www.ladiablerietattoo.com{uri} permanent
    '';
  };
}
