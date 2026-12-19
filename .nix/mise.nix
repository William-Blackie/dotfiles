{ pkgs }:
let
  version = "2026.12.13";
  releases = {
    aarch64-darwin = {
      platform = "macos-arm64";
      hash = "sha256-Rbw4SzBM/oMq0k9H+RcHO8jX1h6mCxpg6KTC2xMip/Q=";
    };
    aarch64-linux = {
      platform = "linux-arm64-musl";
      hash = "sha256-hm/1oKsyIAdhNmyi4+aOPBEeXop4ni9V9CQDjERXJdI=";
    };
    x86_64-linux = {
      platform = "linux-x64-musl";
      hash = "sha256-waaeYKhQ3Ss1z2q3geRQpGnpHDJ2NgSB34tJKGlTz2I=";
    };
  };
  release = releases.${pkgs.stdenv.hostPlatform.system};
  src = pkgs.fetchurl {
    url = "https://github.com/jdx/mise/releases/download/v${version}/mise-v${version}-${release.platform}";
    inherit (release) hash;
  };
in
pkgs.runCommandLocal "mise-${version}" { meta.mainProgram = "mise"; } ''
  install -Dm755 ${src} "$out/bin/mise"
''
