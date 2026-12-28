{ lib, pkgs, ... }:
{
  home.packages = with pkgs; [
    # --- python ---
    (python3.withPackages (
      ps: with ps; [
        pip
        virtualenv
        opencv4
        numpy
        jupyterlab
        notebook
        libtmux # tmux-window-name
        tox
      ]
    ))
    swig
    uv
    ruff

    # --- node ---
    nodejs
    pnpm

    # --- go ---
    go
    gopls
    gotools

    # --- rust ---
    rustup
    cargo-update
    cargo-zigbuild
    libgit2
    libssh2
    openssl
    pkg-config

    # --- java ---
    jdk21
    maven
    gradle

    # --- lua ---
    lua5_4
    luarocks
    lua54Packages.luacheck
    stylua

    # --- c / c++ ---
    gcc
    (lib.setPrio 20 clang)
    (lib.setPrio 21 clang_21) # bin/clang collides with clang
    clang-tools
    llvm
    lldb
    gdb
    gnumake
    cmake
    ninja
    meson
    # TODO: drop once nixpkgs relaxes conan's python-dateutil<3 pin
    (conan.overridePythonAttrs (old: {
      pythonRelaxDeps = (old.pythonRelaxDeps or [ ]) ++ [ "python-dateutil" ];
    }))
    bear
    cppcheck
    valgrind
    gtest
    boost
    (lib.setPrio 20 pkgsCross.mingw-msvcrt-x86_64.buildPackages.gcc)

    # --- nix / nixpkgs ---
    nixfmt
    nixpkgs-review

    # --- scientific / build deps ---
    ffmpeg
    arduino-cli
    bison
    flex
    eigen
    spglib
    jkqtplotter
    libarchive
    msgpack-cxx
    glew
    mmtf-cpp
    libmsym
    hdf5

    # --- latex / docs ---
    texliveMedium
    graphviz
    plantuml
    pandoc
    texi2html
  ];

  home.extraOutputsToInstall = [
    "devman"
  ];

  home.sessionVariables.ANDROID_HOME = "$HOME/Android/Sdk";
  home.sessionVariables.UV_VENV_SEED = "1";

  # writable SDK so Android Studio / Gradle can add to it; only missing packages hit the network
  home.activation.androidSdk = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    sdk="$HOME/Android/Sdk"
    missing=()
    for p in platform-tools "cmdline-tools;latest" emulator "platforms;android-37.0" "build-tools;37.0.0"; do
      [ -d "$sdk/''${p//;//}" ] || missing+=("$p")
    done
    if [ ''${#missing[@]} -gt 0 ]; then
      run ${pkgs.bash}/bin/bash -c 'yes | ${pkgs.android-studio-tools}/bin/sdkmanager --sdk_root="$0" "''${@}" >/dev/null' "$sdk" "''${missing[@]}"
    fi
  '';

  home.activation.rustupToolchain = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if ! ${pkgs.rustup}/bin/rustup show active-toolchain >/dev/null 2>&1; then
      run ${pkgs.rustup}/bin/rustup default stable
    fi
    # cross-compile std for Windows and macOS (Apple Silicon); skip when present, add hits the network
    for target in x86_64-pc-windows-gnu aarch64-apple-darwin; do
      if ! ${pkgs.rustup}/bin/rustup target list --installed | grep -qx "$target"; then
        run ${pkgs.rustup}/bin/rustup target add "$target"
      fi
    done
  '';
}
