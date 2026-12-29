# Private agent skills (<name>/SKILL.md at any depth), linked for every AI tool.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  home = config.home.homeDirectory;
  repo = "${home}/Projects/skills";
  targets = [
    "${home}/.claude/skills"
    "${home}/.agents/skills" # codex, antigravity
  ];
in
{
  # needs the ssh key, so a fresh machine only warns
  home.activation.agentSkills = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [ ! -d "${repo}/.git" ]; then
      run ${pkgs.coreutils}/bin/env GIT_SSH_COMMAND="${pkgs.openssh}/bin/ssh -o BatchMode=yes" \
        ${pkgs.git}/bin/git clone git@github.com:antonkesy/skills.git "${repo}" ||
        warnEcho "skills: clone failed, set up the ssh key and rerun 'make home'"
    fi
    if [ -d "${repo}/.git" ]; then
      for target in ${lib.escapeShellArgs targets}; do
        run mkdir -p "$target"
        for link in "$target"/*; do
          if [ -L "$link" ] && [ ! -e "$link" ] && [[ "$(readlink "$link")" == "${repo}/"* ]]; then
            run rm "$link"
          fi
        done
        ${pkgs.findutils}/bin/find "${repo}" -name .git -prune -o -type f -name SKILL.md -print |
        while IFS= read -r skill; do
          dir="$(dirname "$skill")"
          link="$target/$(basename "$dir")"
          if [ -e "$link" ] && [ ! -L "$link" ]; then
            warnEcho "skills: $link exists, not linking"
          else
            run ln -sfn "$dir" "$link"
          fi
        done
      done
    fi
  '';
}
