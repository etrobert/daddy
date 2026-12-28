{ lib, pkgs, ... }:
{
  nixpkgs.hostPlatform = "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = true;

  boot.loader.systemd-boot.enable = true;

  networking.hostId = "eb21b81a";
  services.zfs.autoScrub.enable = true;

  networking.hostName = "daddy";

  # OVH assigns these statically; IPv4 comes over DHCP.
  networking.interfaces.eno3.ipv6.addresses = [
    {
      address = "2001:41d0:403:2a26::1";
      prefixLength = 128;
    }
  ];
  networking.defaultGateway6 = {
    address = "2001:41d0:403:2aff:ff:ff:ff:ff";
    interface = "eno3";
  };

  # Headless: a failed mount must not stop sshd and the network
  systemd.enableEmergencyMode = false;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  # setup's module opens mosh on the tailnet only, which daddy is not on.
  programs.mosh.openFirewall = lib.mkForce true;

  services.caddy = {
    enable = true;
    openFirewall = true;
  };

  environment.systemPackages = [
    pkgs.neovim
    # For SSH sessions from Ghostty, which set TERM=xterm-ghostty.
    pkgs.ghostty.terminfo
  ];

  sops.defaultSopsFile = ./secrets.yaml;

  users.mutableUsers = false;
  security.sudo.wheelNeedsPassword = false;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "--delete-older-than 10d";
  };

  system.autoUpgrade = {
    enable = true;
    flake = "github:etrobert/daddy#daddy";
    # --upgrade only updates channels; nixos-rebuild warns on every run.
    upgrade = false;
    dates = "*:0/5";
    allowReboot = true;
  };

  system.stateVersion = "26.11";
}
