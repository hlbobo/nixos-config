{
  description = "NixOS configuration with flakes";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.xz";

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, nixos-hardware, noctalia, home-manager, zen-browser, ... }@inputs: {
    # replace <your-hostname> with your actual hostname
    nixosConfigurations.bobo = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        noctalia.nixosModules.default
	home-manager.nixosModules.home-manager
        nixos-hardware.nixosModules.asus-fx506hm
        ./hardware-configuration.nix
	./configuration.nix
      ];
    };
  };
}
