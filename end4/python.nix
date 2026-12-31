# The shell's scripts expect a Python virtual environment to activate. This is
# one made of nixpkgs packages.
{
  lib,
  python3,
  writeTextDir,
  gdk-pixbuf,
  glib,
  gnome-desktop,
  gobject-introspection,
}:
let
  python = python3.withPackages (
    p: with p; [
      click
      google-auth
      loguru
      materialyoucolor
      numpy
      opencv4
      pillow
      psutil
      pycairo
      pygobject3
      requests
      setproctitle
      tqdm
    ]
  );
  typelibs = lib.makeSearchPath "lib/girepository-1.0" [
    gdk-pixbuf
    (lib.getLib glib)
    gnome-desktop
    gobject-introspection
  ];
in
writeTextDir "bin/activate" ''
  _old_path="$PATH"
  _old_typelibs="''${GI_TYPELIB_PATH-}"
  export PATH="${python}/bin:$PATH"
  export GI_TYPELIB_PATH="${typelibs}''${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}"
  deactivate() {
    export PATH="$_old_path" GI_TYPELIB_PATH="$_old_typelibs"
  }
''
