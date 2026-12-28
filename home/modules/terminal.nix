{ lib, pkgs, ... }:
{
  home.packages = with pkgs; [
    # --- rust ---
    ripgrep
    fd
    procs
    bottom
    dysk
    typos
    lychee

    # --- go ---
    lazygit

    # --- cli ---
    jq
    yq-go
    tealdeer
    fastfetch
    codespell
    shellcheck
    tree
    act
    just
    trash-cli
    libzint
    claude-code
    codex
    antigravity-cli

    # --- python ---
    gdown
    yt-dlp
    pre-commit
    python3Packages.shtab

    # --- terminal ---
    tmux
    zsh
    fzf
    atuin
    zoxide
    bat
    eza
    yazi
    xsel
    wl-clipboard
    atop
    btop
  ];

  # merged, not linked: claude rewrites this file
  home.activation.claudeNoCoAuthor = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    settings="$HOME/.claude/settings.json"
    if [ ! -s "$settings" ]; then
      run mkdir -p "$HOME/.claude"
      run cp --no-preserve=mode ${pkgs.writeText "claude-settings.json" "{}"} "$settings"
    fi
    if ! ${pkgs.jq}/bin/jq -e '.attribution.commit == ""' "$settings" >/dev/null 2>&1; then
      run ${pkgs.bash}/bin/bash -c '${pkgs.jq}/bin/jq ".attribution.commit = \"\"" "$0" >"$0.tmp" && cat "$0.tmp" >"$0"; rc=$?; rm -f "$0.tmp"; exit $rc' "$settings"
    fi
  '';
}
