# DevOps track, stage 3: shell scripting for automation.
# Sources (as of 2026-12): GNU Bash manual https://www.gnu.org/software/bash/manual/ ,
# ShellCheck wiki https://www.shellcheck.net/wiki/ , crontab(5) https://man7.org/linux/man-pages/man5/crontab.5.html ,
# jq manual https://jqlang.org/manual/ , Google Shell Style Guide https://google.github.io/styleguide/shellguide.html
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  labInputs = with pkgs; [python3 shellcheck jq gnutar gzip];
}
