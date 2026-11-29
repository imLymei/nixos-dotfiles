{
  description = "Lymei's NixOS";
  inputs = {
    nixpkgs.url = "nixpkgs/26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    luarocks.url = "github:nix-community/luarocks-nix";
    strata-nix.url = "github:Yunor743/strata.nix";
    artcraft.url = "github:ipeglin/artcraft-nix";
  };

  outputs = {
    self,
    nixpkgs,
    strata-nix,
    home-manager,
    ...
  } @ inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = {inherit inputs;};
            users.lymei = import ./home.nix;
            backupFileExtension = "backup";
          };
        }

        strata-nix.nixosModules.default
        {
          services.strata.enable = true;
        }

        inputs.artcraft.nixosModules.default
        {
          programs.artcraft = {
            enable = true;
            apps = ["photocraft"];
          };
        }
      ];
    };
  };
}
