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

    # --- go ---
    go
    gopls
    (lib.lowPrio gotools) # bin/bundle collides with ruby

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

    # --- haskell ---
    ghc
    cabal-install
    stack
    haskell-language-server

    # --- ocaml ---
    ocaml
    opam
    dune_3

    # --- lua ---
    lua5_4
    luarocks
    lua54Packages.luacheck
    stylua

    # --- dart / flutter ---
    flutter

    # --- racket ---
    racket
    graphviz

    # --- dotnet ---
    (dotnetCorePackages.combinePackages [
      dotnetCorePackages.sdk_6_0
      dotnetCorePackages.sdk_7_0
      dotnetCorePackages.sdk_8_0
      dotnetCorePackages.sdk_9_0
      dotnetCorePackages.sdk_10_0
    ])
    powershell

    # --- c / c++ ---
    gcc
    (lib.setPrio 20 clang)
    (lib.setPrio 21 clang_21) # bin/clang collides with clang
    # icx/icpx/ifx only; the full toolkit pulls in vtune, mpi, mkl
    (lib.setPrio 22 (
      intel-oneapi-toolkit.override {
        components = [
          "intel.oneapi.lin.dpcpp-cpp-compiler"
          "intel.oneapi.lin.ifort-compiler"
        ];
      }
    ))
    clang-tools
    llvm
    lldb
    gdb
    gnumake
    cmake
    ninja
    meson
    conan
    bear
    cppcheck
    valgrind
    gtest
    boost
    (lib.setPrio 20 pkgsCross.mingwW64.buildPackages.gcc)

    # --- ruby / php / r ---
    ruby
    php
    php.packages.composer
    R

    # --- scientific / build deps ---
    ffmpeg-full
    qt6.qtbase
    bazel
    arduino-cli
    bison
    flex
    eigen
    spglib
    jkqtplotter
    openbabel
    libarchive
    msgpack-cxx
    glew
    mmtf-cpp
    libmsym
    hdf5
    vtk

    # --- latex / docs ---
    texliveFull
    plantuml
    pandoc
    texi2html

    # --- android ---
    android-tools
  ];

  home.extraOutputsToInstall = [
    "devman"
    "devdoc"
  ];

  home.sessionVariables.ANDROID_HOME = "$HOME/Android/Sdk";
  home.sessionVariables.UV_VENV_SEED = "1";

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
