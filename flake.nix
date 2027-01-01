{
  description = "MacBook Air: Aurora NixOS + Hyprland + Home Manager";

  inputs = {
    aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    { aurora, home-manager, ... }@inputs:
    let
      user = import ./user.nix;
      system = aurora.inputs.nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        specialArgs = { inherit inputs user; };
        modules = [
          aurora.inputs.apple-silicon.nixosModules.default
          aurora.nixosModules.default
          aurora.nixosModules.image
          aurora.nixosModules.installed
          {
            nixpkgs.overlays = [
              aurora.inputs.apple-silicon.overlays.default
              aurora.overlays.default
            ];
            nix.registry.nixpkgs.flake = aurora.inputs.nixpkgs.lib.mkDefault aurora.inputs.nixpkgs;
          }
          ./machine.nix
          ./owner.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "hm-backup";
              extraSpecialArgs = { inherit inputs user; };
              users.${user.name} = import ./home;
            };
          }
        ];
      };
    in
    {
      nixosConfigurations = {
        aurora = system;
      }
      // {
        ${system.config.networking.hostName} = system;
      };
    };
}
