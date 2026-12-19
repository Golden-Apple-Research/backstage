{ pkgs, ... }:

{
  packages = with pkgs; [
    cacert
    coreutils
    curl
    docker
    gcc
    git
    gnumake
    pkg-config
    python3
    sqlite
  ];

  # Vite+ provisions the exact Node.js version from .node-version.
  # Keep its runtime/cache inside the persistent sandbox root filesystem.
  env.VP_HOME = "/home/devenv/.vite-plus";
  env.BACKSTAGE_GLIBC_LOADER = "${pkgs.glibc}/lib64/ld-linux-x86-64.so.2";
  enterShell = ''
    # Official Vite+/Node binaries additionally need libstdc++. Append it to
    # devenv's existing search path instead of replacing Nix's runtime setup.
    export LD_LIBRARY_PATH="${pkgs.stdenv.cc.cc.lib}/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export PATH="$VP_HOME/bin:$PATH"
    echo "Backstage devenv (Node.js is managed by Vite+)"
    echo "Run 'vp env install' after changing .node-version."
  '';
}
