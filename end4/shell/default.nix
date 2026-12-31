# end-4's Quickshell config, changed only where it assumes Arch or where my
# shortcuts need a way in.
{
  runCommand,
  dots,
  fprintd,
  sound-theme-freedesktop,
  xkeyboard_config,
}:
runCommand "end4-shell" { } ''
  cp -r ${dots}/dots/.config/quickshell/ii $out
  chmod -R u+w $out
  cd $out
  cp ${./UserKeys.qml} UserKeys.qml
  substituteInPlace shell.qml --replace-fail "ReloadPopup {}" "ReloadPopup {}
      UserKeys {}"

  # Paths
  substituteInPlace modules/common/panels/lock/pam/fprintd.conf \
    --replace-fail pam_fprintd.so ${fprintd}/lib/security/pam_fprintd.so
  substituteInPlace services/HyprlandXkb.qml --replace-fail /usr/share ${xkeyboard_config}/share
  substituteInPlace services/Audio.qml --replace-fail /usr/share ${sound-theme-freedesktop}/share
  substituteInPlace scripts/colors/switchwall.sh scripts/musicRecognition/recognize-music.sh \
    --replace-fail '#!/bin/bash' '#!/usr/bin/env bash'

  # Wallpapers with brackets in their name had no thumbnail: the path was
  # encoded twice.
  substituteInPlace modules/common/widgets/ThumbnailImage.qml \
    --replace-fail 'FileUtils.trimFileProtocol(`''${Qt.resolvedUrl(sourcePath)}`)' \
      'FileUtils.trimFileProtocol(sourcePath)'
  # And none on a scaled screen: they were made in a smaller size than is shown.
  # The scale is only known once the window is open, so follow it.
  substituteInPlace modules/ii/wallpaperSelector/WallpaperSelectorContent.qml \
    --replace-fail 'function updateThumbnails() {' 'readonly property real screenScale: (root.QsWindow.window as QsWindow)?.devicePixelRatio ?? 1
    onScreenScaleChanged: updateThumbnails()

    function updateThumbnails() {' \
    --replace-fail 'Images.thumbnailSizeNameForDimensions(grid.cellWidth - totalImageMargin, grid.cellHeight - totalImageMargin)' \
      'Images.thumbnailSizeNameForDimensions((grid.cellWidth - totalImageMargin) * screenScale, (grid.cellHeight - totalImageMargin) * screenScale)'

  # One failing template must not keep the others from being written.
  substituteInPlace scripts/colors/switchwall.sh \
    --replace-fail 'matugen_args=(--source-color-index 0)' \
      'matugen_args=(--source-color-index 0 --continue-on-error)'

  # kitty runs under another process name on NixOS, and files copied from the
  # store are read-only.
  substituteInPlace scripts/colors/applycolor.sh \
    --replace-fail 'cp "$SCRIPT_DIR' 'cp --no-preserve=mode "$SCRIPT_DIR' \
    --replace-fail 'kill -SIGUSR1 $(pidof kitty)' "pkill -USR1 -f '^(/[^ ]*/)?kitty( |\$)'"

  # Written for version 2 of materialyoucolor. The 2021 colors are the ones
  # matugen makes.
  substituteInPlace scripts/colors/generate_colors_material.py \
    --replace-fail primary_paletteKeyColor primaryPaletteKeyColor \
    --replace-fail 'Scheme(hct, darkmode, 0.0)' 'Scheme(hct, darkmode, 0.0, "2021")' \
    --replace-fail 'for color in vars(MaterialDynamicColors)' 'MaterialDynamicColors = MaterialDynamicColors("2021")
  for color in vars(MaterialDynamicColors)'

  # The session runs under uwsm. Apps get a scope of their own, or closing one
  # with Alt+C would end the shell as well.
  substituteInPlace modules/common/functions/Session.qml \
    --replace-fail '["pkill", "-i", "Hyprland"]' '["uwsm", "stop"]'
  grep -rlE 'esktopEntry\??\.execute\(\)' modules | xargs sed -i -E \
    's/((root\.)?desktopEntry)\??\.execute\(\)/if (\1) Quickshell.execDetached(["uwsm", "app", "--", \1.id + ".desktop"])/'
  substituteInPlace services/LauncherSearch.qml \
    --replace-fail '                        entry.execute();' \
      '                        Quickshell.execDetached(["uwsm", "app", "--", entry.id + ".desktop"]);'

  # Follows brightness changes made with brightnessctl, see UserKeys.qml.
  substituteInPlace services/Brightness.qml \
    --replace-fail 'property bool ready: false' 'property bool ready: false
        property bool following: true' \
    --replace-fail 'function syncBrightness() {' 'function syncBrightness() {
            if (monitor.following) return;' \
    --replace-fail 'function setBrightness(value: real): void {' 'function setBrightness(value: real): void {
            monitor.following = false;'

  # Names for keys that are bound by position, for the cheatsheet.
  substituteInPlace services/HyprlandKeybinds.qml \
    --replace-fail 'root.keybinds = JSON.parse(text)' 'const names = ({ 10: "1", 11: "2", 12: "3", 13: "4", 14: "5", 15: "6", 16: "7", 17: "8", 18: "9", 19: "0", 20: "-", 21: "=", 49: "`", 59: ",", 196: "fn", 201: "Copilot" })
                    root.keybinds = JSON.parse(text).map(bind => Object.assign(bind, { key: bind.key || names[bind.keycode] || "" }))'
''
