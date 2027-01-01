{
  assets,
  src,
  lib,
  stdenvNoCC,
  installFonts,
  kdePackages,
  formats,
  themeConfig ? null,
  embeddedTheme ? "amiya",
}:
let
  inherit (lib) licenses optionalString platforms;

  configFile = (formats.ini { }).generate "" { General = themeConfig; };
  basePath = "$out/share/sddm/themes/sddm-theme-arknights";
  sedString = "ConfigFile=Themes/";
in
stdenvNoCC.mkDerivation {
  inherit src;

  pname = "sddm-theme-arknights";
  version = "0.1";

  dontWrapQtApps = true;

  nativeBuildInputs = [ installFonts ];

  propagatedBuildInputs = with kdePackages; [
    # avoid .dev outputs propagation
    qtsvg.out
    qtmultimedia.out
    qtvirtualkeyboard.out
  ];

  installPhase =
    let
      default_theme = "amiya";
    in
    ''
      runHook preInstall

      mkdir -p ${basePath}
      cp -r $src/* ${basePath}

      # Import external files
      mkdir -p ${basePath}/Backgrounds/
      chmod -R u+w ${basePath}/Backgrounds/
      cp ${assets}/wallpapers/* ${basePath}/Backgrounds/
    ''
    + optionalString (embeddedTheme != default_theme) ''

      # Replace ${default_theme}.conf with embedded theme in metadata.desktop on line 9.
      # ConfigFile=Themes/${default_theme}.conf.
      sed -i "s|^${sedString}.*\\.conf$|${sedString}${embeddedTheme}.conf|" ${basePath}/metadata.desktop
    ''
    + optionalString (themeConfig != null) ''
      chmod u+w ${basePath}/Themes/
      ln -sf ${configFile} ${basePath}/Themes/${embeddedTheme}.conf.user
    ''
    + ''
      runHook postInstall
    '';

  meta = {
    description = "Arknights (and Endfield) theme for SDDM.";
    homepage = "https://github.com/axelmychro/sddm-theme-arknights";
    license = licenses.gpl3;
    platforms = platforms.linux;
    # TODO: Maintainers.
  };
}
