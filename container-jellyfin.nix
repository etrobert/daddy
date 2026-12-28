# Jellyfin inside a user's container, on port 8096 of the container's tailnet.
# It reads whatever the container bind-mounts, such as Transmission's
# /storage/data/torrents (read-only, world-readable) and /storage/music (group
# users); libraries are added in its web UI.
{
  services.jellyfin.enable = true;

  # /storage/music belongs to the users group.
  users.users.jellyfin.extraGroups = [ "users" ];

  # Tailnet only, rather than the module's openFirewall on every interface.
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 8096 ];
}
