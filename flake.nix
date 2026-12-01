{
  description = "Vesktop — custom Discord desktop app, wrapped from upstream AppImage releases";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (
        system:
        rec {
          vesktop = nixpkgs.legacyPackages.${system}.callPackage ./package.nix { };
          default = vesktop;
        }
      );

      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/vesktop";
          meta.description = "Launch Vesktop";
        };
      });
    };
}
