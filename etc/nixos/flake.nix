{
  description = "Snapspc NixOS Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    umbriel.url = "github:noctalia-dev/umbriel/cachix";

    inir = {
      url = "github:snowarch/inir";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ws-control-center = {
      url = "github:Crowdrocker/WS-Control-Center";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, umbriel, inir, luciole, ... }@inputs: {
    nixosConfigurations.Snapspc = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {
        inherit inputs;
        userName = "wehttamsnaps";
        hostName = "Snapspc";
      };
      modules = [
        ./configuration.nix
        ./modules/ollama.nix
        ./modules/ws-control-center.nix
        umbriel.nixosModules.default
        inir.nixosModules.default
        luciole.nixosModules.default
      ];
    };
  };
}
