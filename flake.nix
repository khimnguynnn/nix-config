{
  description = "Declarative NixOS workstation for Minisforum MS-01 (khiemnd)";

  inputs = {
    # Pinned to the exact nixpkgs revision the machine was installed with
    # (NixOS 26.11, 26.11.2553.58ac2f0e900f). Update deliberately with
    # `nix flake update nixpkgs` and validate before switching.
    nixpkgs.url = "github:NixOS/nixpkgs/58ac2f0e900fb9d4929b18f4e4c5864aeabeb978";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Official Caelestia shell flake (home-manager module).
    caelestia = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Official SilentSDDM flake (NixOS module).
    silentSDDM = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Pure-C Wayland Alt+Tab switcher (hold-Alt overlay, release to commit).
    # Draws its own Cairo/Pango UI, no GTK/Electron runtime.
    snappy-switcher = {
      url = "github:OpalAayan/snappy-switcher";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      username = "khiemnd";
    in
    {
      nixosConfigurations.ms01 = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs username; };
        modules = [
          ./hosts/ms01

          inputs.sops-nix.nixosModules.sops
          inputs.silentSDDM.nixosModules.default

          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-bak";
            home-manager.extraSpecialArgs = { inherit inputs username; };
            home-manager.users.${username} = import ./home/khiemnd;
          }
        ];
      };

      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;
    };
}
