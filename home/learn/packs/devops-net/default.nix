# DevOps track, stage 2: networking, DNS, HTTP, TLS and SSH.
# Sources (as of 2026-12): RFC 1918 (private addresses) https://www.rfc-editor.org/rfc/rfc1918 ,
# RFC 4632 (CIDR) https://www.rfc-editor.org/rfc/rfc4632 , RFC 9110 (HTTP semantics) https://www.rfc-editor.org/rfc/rfc9110 ,
# MDN HTTP status codes https://developer.mozilla.org/en-US/docs/Web/HTTP/Status ,
# OpenSSH manuals https://www.openssh.com/manual.html (ssh_config(5), ssh-keygen(1))
{
  pkgs,
  tomlPack,
  ...
}:
tomlPack ./. {
  sharedLib = ../_shared/devops-lib.sh;
  labInputs = with pkgs; [python3 curl openssl openssh];
}
