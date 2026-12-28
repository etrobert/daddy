{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko-zfs = {
      url = "github:numtide/disko-zfs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.disko.follows = "disko";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # deploy: setup's CI advances it only once every host builds
    etrobert-setup.url = "github:etrobert/setup/deploy";
  };

  outputs =
    {
      nixpkgs,
      disko,
      disko-zfs,
      sops-nix,
      etrobert-setup,
      ...
    }:
    {
      nixosConfigurations.daddy = nixpkgs.lib.nixosSystem {
        modules = [
          disko.nixosModules.disko
          disko-zfs.nixosModules.default
          sops-nix.nixosModules.sops
          etrobert-setup.inputs.agenix.nixosModules.default
          etrobert-setup.nixosModules.ports
          etrobert-setup.nixosModules.draw
          etrobert-setup.nixosModules.countdown
          etrobert-setup.nixosModules.nutricalc
          etrobert-setup.nixosModules.creatures
          etrobert-setup.nixosModules.rift-radar
          etrobert-setup.nixosModules.umami
          {
            programs.mosh = {
              enable = true;
              package = etrobert-setup.packages.x86_64-linux.mosh;
            };
          }
          ./configuration.nix
          ./disko.nix
          ./lidarr.nix
          ./navidrome.nix
          ./roms.nix
          (import ./user-container.nix {
            name = "paal";
            subnet = 2;
            user = ./users/paal.nix;
            bindMounts = {
              "/storage/music".isReadOnly = false;
              # Read-only; Jellyfin reads Transmission downloads from here.
              "/storage/data/torrents" = { };
              "/var/lib/slskd/downloads" = { };
              # RomM's fixed library path.
              "/var/lib/romm/library" = {
                hostPath = "/storage/roms";
                isReadOnly = false;
              };
            };
            modules = [
              ./container-romm.nix
              ./container-jellyfin.nix
              ./romm-oidc-paal.nix
            ];
          })
          (import ./peira.nix { inherit etrobert-setup; })
          ./slskd.nix
          ./transmission.nix
          ./wireguard.nix
          ./users/soft.nix
          ./users/softer.nix
          ./users/paal.nix
        ];
      };

      formatter = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-darwin" ] (
        system: nixpkgs.legacyPackages.${system}.nixfmt-tree
      );
    };
}
