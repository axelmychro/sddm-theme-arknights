{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    filter
    hasSuffix
    mkDefault
    mkEnableOption
    mkIf
    mkOption
    removeSuffix
    ;
  inherit (lib.types) enum path;
  cfg = config.programs.sddm-theme-arknights;

  # Themes/*.conf
  themes = map (removeSuffix ".conf") (
    filter (hasSuffix ".conf") (builtins.attrNames (builtins.readDir ../Themes))
  );
  package = pkgs.callPackage ./package.nix {
    inherit (cfg) assets src;
    embeddedTheme = cfg.theme;
  };
in
{
  options.programs.sddm-theme-arknights = {
    enable = mkEnableOption "Arknights (and Endfield) theme for SDDM.";

    theme = mkOption {
      type = enum themes;
      default = "amiya";
      example = "timeless_nascence";
      description = "Which theme to use.";
    };
    assets = mkOption {
      type = path;
      internal = true;
    };
    src = mkOption {
      type = path;
      internal = true;
    };
  };
  config = mkIf cfg.enable {
    environment.systemPackages = [ package ];
    fonts.packages = [ package ];

    services.displayManager.sddm = {
      enable = true;
      wayland.enable = mkDefault true;
      theme = "sddm-theme-arknights";
      extraPackages = package.propagatedBuildInputs;
      settings.General.InputMethod = "qtvirtualkeyboard";
    };
  };
}
