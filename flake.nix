{
  description = "Nix configuration with Snowfall Lib";

  inputs = {
    # Core
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    snowfall-lib.url = "github:snowfallorg/lib";

    # System management
    darwin.url = "github:LnL7/nix-darwin";
    home-manager.url = "github:nix-community/home-manager";
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";

    # Development tools
    lazyvim.url = "github:pfassina/lazyvim-nix";
    claude-code.url = "github:sadjow/claude-code-nix";

    # Input follows
    snowfall-lib.inputs.nixpkgs.follows = "nixpkgs";
    darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    lazyvim.inputs.nixpkgs.follows = "nixpkgs";
    claude-code.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs:
    inputs.snowfall-lib.mkFlake {
      inputs = inputs // {
        # Snowfall probes legacyPackages.x86_64-linux.nix for channels.
        # Home Manager exposes its CI tests there, so skip that probe.
        home-manager = builtins.removeAttrs inputs.home-manager [ "legacyPackages" ];
      };
      src = ./.;

      # Configure Snowfall Lib
      snowfall = {
        meta = {
          name = "nix-config";
          title = "Karl's Nix Configuration";
        };

        namespace = "killtw";
      };

      # Configure NixPkgs channels
      channels-config = {
        # Allow unfree packages
        allowUnfree = true;
      };

      # External modules configuration
      homes.modules = with inputs; [
        lazyvim.homeManagerModules.default
      ];

      systems.modules.darwin = with inputs; [
        nix-homebrew.darwinModules.nix-homebrew
      ];
    };
}
