{
  theme,
  kdePackages,
  makeFontsConf,
  writeShellScriptBin,
}:
let
  # reuse the theme's own Qt dependencies
  sddm = kdePackages.sddm.override { extraPackages = theme.propagatedBuildInputs; };
  fonts = makeFontsConf { fontDirectories = [ "${theme}/share/fonts" ]; };
in
writeShellScriptBin "test-sddm-theme" ''
  export FONTCONFIG_FILE=${fonts}
  export QT_IM_MODULE=qtvirtualkeyboard
  exec ${sddm}/bin/sddm-greeter-qt6 --test-mode \
    --theme ${theme}/share/sddm/themes/sddm-theme-arknights
''
