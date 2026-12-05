{
  pkgs,
  config,
  ...
}: let
  pm2 = pkgs.pm2;
  pm2Home = "${config.home.homeDirectory}/.pm2";
in {
  # pm2 process manager on the VPS servers (profile = "server"), replacing the
  # nvm-installed pm2 and the root-written `pm2 startup` unit. Runs as a
  # systemd user service, so the user needs lingering
  # (`loginctl enable-linger <user>`) to start at boot without a login.
  #
  # Apps are not declared here: the process list is pm2's own state, saved with
  # `pm2 save` to ~/.pm2/dump.pm2 and restored at boot with `pm2 resurrect`.
  home.packages = [pm2];
  home.sessionVariables.PM2_HOME = pm2Home;

  systemd.user.services.pm2 = {
    Unit = {
      Description = "PM2 process manager";
      Documentation = ["https://pm2.keymetrics.io/"];
      After = ["network-online.target"];
    };
    Service = {
      Type = "forking";
      PIDFile = "${pm2Home}/pm2.pid";
      Environment = [
        "PM2_HOME=${pm2Home}"
        # Apps are shell/python/node scripts; give them the user's Nix profile
        # plus system-manager and distro paths.
        "PATH=${pm2}/bin:${pkgs.nodejs_22}/bin:${config.home.profileDirectory}/bin:/run/system-manager/sw/bin:/usr/local/bin:/usr/bin:/bin"
      ];
      WorkingDirectory = config.home.homeDirectory;
      ExecStart = "${pm2}/bin/pm2 resurrect";
      ExecReload = "${pm2}/bin/pm2 reload all";
      ExecStop = "${pm2}/bin/pm2 kill";
      Restart = "on-failure";
      LimitNOFILE = "infinity";
    };
    Install.WantedBy = ["default.target"];
  };
}
