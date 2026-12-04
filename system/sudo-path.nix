{...}: {
  # Ubuntu's sudo resets PATH to `secure_path`, which doesn't include
  # system-manager's profile, so `sudo tailscale ...` failed with "command not
  # found". Extend it (Ubuntu 24.04 default + system-manager). Copied, not
  # symlinked, with 0440: sudo rejects anything else in sudoers.d.
  environment.etc."sudoers.d/10-system-manager-path" = {
    mode = "0440";
    text = ''
      Defaults secure_path="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/snap/bin:/run/system-manager/sw/bin"
    '';
  };
}
