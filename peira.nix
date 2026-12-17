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
  };

  networking.nat = {
    enable = true;
    internalInterfaces = [ "ve-+" ];
    externalInterface = "eno3";
  };

  services.caddy.virtualHosts = {
    "dav.etiennerobert.com".extraConfig = /* caddy */ ''
      reverse_proxy 10.233.1.2:5232
    '';
    "www.ladiablerietattoo.com".extraConfig = /* caddy */ ''
      reverse_proxy 10.233.1.2:3000
    '';
    "ladiablerietattoo.com".extraConfig = /* caddy */ ''
      redir https://www.ladiablerietattoo.com{uri} permanent
    '';
  };
}
