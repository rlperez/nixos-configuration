{
  description = "Desktop NixOS System";

  inputs = {
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-ld = {
      url = "github:Mic92/nix-ld";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs =
    {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };

    nix-cachyos-kernel = {
      url = "github:xddxdd/nix-cachyos-kernel/release";
    };

    nvfetcher.url = "github:berberman/nvfetcher";
  };

  outputs = { self, home-manager, nixpkgs, nix-cachyos-kernel, nix-ld, nvfetcher, ... } @inputs: {
    nixosConfigurations = {
      nixos = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs;
        };
        system = "x86_64-linux";
        modules = [
          ({ pkgs, ... }: {
            nixpkgs.overlays = [
              (import ./overlays/default.nix)

              nix-cachyos-kernel.overlays.pinned

              (final: prev: {
                inherit (prev.lixPackageSets.stable)
                  nixpkgs-review
                  nix-eval-jobs
                  nix-fast-build
                  colmena;
                  gitbutler = prev.gitbutler.overrideAttrs (old: {
                    RUST_MIN_STACK = "134217728";
                    CARGO_PROFILE_RELEASE_LTO = "false";
                    CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "16";
                    NODE_OPTIONS = "--max-old-space-size=8192";
                  });
              })
            ];

            nix.package = pkgs.lixPackageSets.stable.lix;
          })
          nix-ld.nixosModules.nix-ld
          home-manager.nixosModules.home-manager
          ./configuration.nix
        ];
      };
    };

    devShells.x86_64-linux.default =
      let
        system = "x86_64-linux";
        pkgs = import nixpkgs {
          system = system;
        };
      in
      pkgs.mkShell {
        packages = [
          nvfetcher.packages.${system}.default
        ];
      };
  };
}
