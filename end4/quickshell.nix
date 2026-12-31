# Quickshell with the QML modules that the shell imports.
{
  lib,
  stdenvNoCC,
  quickshell,
  qt6,
  kdePackages,
}:
stdenvNoCC.mkDerivation {
  pname = "quickshell-end4";
  inherit (quickshell) version;
  dontUnpack = true;

  nativeBuildInputs = [ qt6.wrapQtAppsHook ];
  buildInputs = [
    kdePackages.kirigami
    kdePackages.syntax-highlighting
    qt6.qt5compat
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtimageformats
    qt6.qtmultimedia
    qt6.qtpositioning
    qt6.qtsvg
    qt6.qtwayland
  ];
  dontWrapQtApps = true;

  installPhase = ''
    mkdir -p $out/bin
    for name in qs quickshell; do
      makeWrapper ${lib.getExe' quickshell "quickshell"} $out/bin/$name "''${qtWrapperArgs[@]}"
    done
  '';

  meta.mainProgram = "qs";
}
