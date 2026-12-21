{
  config,
  pkgs,
  lib,
  ...
}:

{
  # aws-sso-cli: secure replacement for `aws configure sso`. Binary is `aws-sso`.
  # Manages short-lived credentials for multiple IAM Identity Center orgs.
  home.packages = [ pkgs.aws-sso-cli ];

  # Declarative config for both Namitech SSO portals.
  #
  # SSORegion is the region that HOSTS the Identity Center (Tokyo /
  # ap-northeast-1 here) — NOT the region where account resources live. If a
  # login ever fails with a region/endpoint error, this is the one line to
  # change. DefaultRegion is the region the opened account sessions default to.
  #
  # Only config.yaml is managed here; aws-sso writes its token cache and secure
  # store elsewhere under ~/.aws-sso/, so this read-only symlink does not block
  # normal operation.
  home.file.".aws-sso/config.yaml".text = ''
    # Managed by nix-config (home/khiemnd/devops/aws-sso.nix). Do not edit by
    # hand — `aws-sso setup wizard` cannot write to this symlink.
    SSOConfig:
      namitech:
        SSORegion: ap-northeast-1
        StartUrl: https://namitechsso.awsapps.com/start
        DefaultRegion: ap-northeast-1
      platform:
        SSORegion: ap-northeast-1
        StartUrl: https://namitechplatformsso.awsapps.com/start
        DefaultRegion: ap-northeast-1

    # Which org `aws-sso` uses when --sso is not given.
    DefaultSSO: namitech

    # Open AWS console sessions for longer than the 1h default where allowed.
    ConsoleDuration: 240
  '';
}
