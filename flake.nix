{
  description = "Arknights (and Endfield) theme for SDDM.";

  inputs = {
    assets = {
      url = "github:axelmychro/assets";
      flake = false;
    };
    devel.url = "github:axelmychro/devel";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
  };

  outputs =
    {
      self,
      assets,
      devel,
      nixpkgs,
    }:
    let
      system_architecture = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system_architecture};
      src = self;

      dev = devel.lib.mkDevel {
        inherit src;
        extra_hooks = {
          qmlformat = {
            enable = true;
            name = "qmlformat";
            entry = "${pkgs.kdePackages.qtdeclarative}/bin/qmlformat -i";
            files = "\\.qml$";
          };
        };
      };
    in
    {
      inherit (dev) checks formatter devShells;

      nixosModules =
        let
          sddm-theme-arknights = {
            imports = [ ./Nix/program.nix ];
            programs.sddm-theme-arknights = {
              src = src.outPath;
              assets = assets.outPath;
            };
          };
        in
        {
          inherit sddm-theme-arknights;
          default = sddm-theme-arknights;
        };

      packages.${system_architecture} =
        let
          default = pkgs.callPackage ./Nix/package.nix { inherit assets src; };
          mkTest = theme: pkgs.callPackage ./Nix/test.nix { inherit theme; };
          withTest = theme: theme // { test = mkTest theme; };
        in
        {
          default = withTest default;
          example = withTest (default.override { embeddedTheme = "firefly"; });
          test = mkTest default;
        };
    };
}
