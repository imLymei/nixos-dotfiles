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
    artcraft.url = "github:ipeglin/artcraft-nix";
    omp.url = "github:can1357/oh-my-pi";
    utatte.url = "github:imLymei/utatte";
    deadlock-mod-manager.url = "github:deadlock-mod-manager/deadlock-mod-manager";
    millennium.url = "github:SteamClientHomebrew/Millennium?dir=packages/nix";
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    ...
  } @ inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {inherit inputs;};
      modules = [
        ./configuration.nix
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = {inherit inputs;};
            users.lymei.imports = [
              ./home.nix
            ];
            backupFileExtension = "backup";
          };
        }

        inputs.artcraft.nixosModules.default
        {
          programs.artcraft = {
            enable = true;
            apps = [
              "photocraft"
              "filmcraft"
            ];
          };
        }
      ];
    };
  };
}
