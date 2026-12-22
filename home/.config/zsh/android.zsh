#!/bin/zsh

# ANDROID_HOME: home.sessionVariables (development.nix)
export PATH="$PATH:$ANDROID_HOME/cmdline-tools/latest/bin"
export PATH="$PATH:$ANDROID_HOME/platform-tools"
export PATH="$PATH:$ANDROID_HOME/emulator"
export PATH="$PATH:/opt/android-studio/bin"
