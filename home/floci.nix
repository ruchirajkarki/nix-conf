{
  pkgs,
  host,
  ...
}: let
  # floci: MIT-licensed local AWS emulator (https://github.com/floci-io/floci).
  # Used by the `learn` devops-cloud labs instead of a real AWS account.
  # Pinned; bump deliberately after reading the release notes.
  image = "floci/floci:2.6.0";
  docker = "${pkgs.docker_29}/bin/docker";
  publish = builtins.concatStringsSep " " (map (ip: "-p ${ip}:4566:4566") host.flociListen);
in {
  # Runs as a user service (the user is in the docker group and has linger),
  # so `make deploy` manages it without sudo. No Docker socket is mounted:
  # in-process services (S3, IAM, STS, DynamoDB, SQS, SNS, SSM, Secrets
  # Manager, KMS, CloudFormation, CloudWatch, EventBridge, Route53, ...) work;
  # Docker-backed ones (Lambda, EC2, ECS, EKS, RDS) are deliberately off,
  # because the socket would let anyone on the tailnet run containers here.
  # State is in memory and resets on restart, which suits disposable labs.
  systemd.user.services.floci = {
    Unit = {
      Description = "floci local AWS emulator (learn devops-cloud labs)";
      After = ["network-online.target"];
    };
    Service = {
      ExecStartPre = "-${docker} rm -f floci";
      ExecStart = "${docker} run --rm --name floci ${publish} -e FLOCI_BASE_URL=http://${host.tailscaleName}.tailc74ba3.ts.net:4566 ${image}";
      ExecStop = "${docker} stop floci";
      Restart = "always";
      RestartSec = 10;
      TimeoutStartSec = 300;
    };
    Install.WantedBy = ["default.target"];
  };
}
