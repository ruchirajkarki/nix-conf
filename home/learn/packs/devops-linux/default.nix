# DevOps track, stage 1: Linux and the shell.
# Sources (as of 2026-12): GNU coreutils manual https://www.gnu.org/software/coreutils/manual/ ,
# man7.org Linux man pages https://man7.org/linux/man-pages/ (signal(7), chmod(1), find(1), systemctl(1), journalctl(1)),
# Filesystem Hierarchy Standard 3.0 https://refspecs.linuxfoundation.org/FHS_3.0/fhs/index.html
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  labInputs = with pkgs; [python3 curl procps];
}
