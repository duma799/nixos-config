{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  buildFHSEnv,
}:
let
  version = "20.10192.1";

  unpacked = stdenvNoCC.mkDerivation {
    pname = "claude-desktop-unpacked";
    inherit version;
    src = fetchurl {
      url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${version}_arm64.deb";
      hash = "sha256-dCVT/kyLJ0CKVKsC5eA2boo+E1GIlmOW2p5Iz5j0Jz4=";
    };
    nativeBuildInputs = [ dpkg ];
    unpackPhase = "dpkg-deb --fsys-tarfile $src | tar -x --no-same-owner --no-same-permissions";
    dontBuild = true;
    dontPatchELF = true;
    dontStrip = true;
    installPhase = ''
      mkdir -p $out
      cp -r usr/lib usr/share $out/
    '';
  };
in
buildFHSEnv {
  pname = "claude-desktop";
  inherit version;

  targetPkgs =
    pkgs: with pkgs; [
      gtk3
      glib
      libnotify
      nss
      nspr
      at-spi2-atk
      at-spi2-core
      libdrm
      libgbm
      mesa
      libGL
      vulkan-loader
      libxkbcommon
      wayland
      libsecret
      libuuid
      pipewire
      alsa-lib
      cups
      dbus
      expat
      cairo
      pango
      fontconfig
      freetype
      systemd
      xdg-utils
      libx11
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxrandr
      libxtst
      libxcb
      libxshmfence
      libxscrnsaver
    ];

  # Dialogs open at scale 1 and only then learn the monitor's fractional scale.
  # When that races with their first resize, they stay stretched and cut off.
  # Integer scaling is known before the window opens.
  runScript = "${unpacked}/lib/claude-desktop/claude-desktop --disable-features=WaylandFractionalScaleV1";

  extraInstallCommands = ''
    mkdir -p $out/share
    cp -r ${unpacked}/share/icons $out/share/
    mkdir -p $out/share/applications
    substitute ${unpacked}/share/applications/com.anthropic.Claude.desktop \
      $out/share/applications/com.anthropic.Claude.desktop \
      --replace-fail "Exec=claude-desktop" "Exec=$out/bin/claude-desktop"
  '';

  meta = {
    description = "Claude desktop app (official Linux beta)";
    homepage = "https://claude.com/download";
    license = lib.licenses.unfree;
    platforms = [ "aarch64-linux" ];
    mainProgram = "claude-desktop";
  };
}
