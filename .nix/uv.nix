{ pkgs }:
let
  # Match projects that enforce an exact required-version for uv.
  # Keep in step with the dot_config/exact_nvim/data/virtualenvs/python/pyproject.toml uv_build floor.
  version = "0.13.10";
  releases = {
    aarch64-darwin = {
      platform = "aarch64-apple-darwin";
      hash = "sha256-5Bm/B1M72/SHlfx5NgHINN1521eoxJzo4lz+OoY5lY0=";
    };
    aarch64-linux = {
      platform = "aarch64-unknown-linux-musl";
      hash = "sha256-aBdAhP5AtjADYcWyA4BmEg3GLJKSDCKg8x9vx0sGa1c=";
    };
    x86_64-linux = {
      platform = "x86_64-unknown-linux-musl";
      hash = "sha256-VZeXA4AIOjQLeYOvBahIJLTbHGK3BZx5aTW3/W3JX9I=";
    };
  };
  release = releases.${pkgs.stdenv.hostPlatform.system};
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "uv";
  inherit version;

  src = pkgs.fetchurl {
    url = "https://github.com/astral-sh/uv/releases/download/${version}/uv-${release.platform}.tar.gz";
    inherit (release) hash;
  };

  nativeBuildInputs = [
    pkgs.installShellFiles
    pkgs.makeBinaryWrapper
  ];
  dontBuild = true;
  dontStrip = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 uv "$out/bin/uv"
    install -Dm755 uvx "$out/bin/uvx"
    installShellCompletion --cmd uv \
      --bash <($out/bin/uv generate-shell-completion bash) \
      --fish <($out/bin/uv generate-shell-completion fish) \
      --zsh <($out/bin/uv generate-shell-completion zsh)
    # Preserve Nixpkgs' certificate handling; uvx invokes the adjacent uv.
    wrapProgram $out/bin/uv --set-default UV_SYSTEM_CERTS 1
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ pkgs.versionCheckHook ];
  doInstallCheck = true;
  meta = {
    inherit (pkgs.uv.meta) description homepage license;
    mainProgram = "uv";
    platforms = builtins.attrNames releases;
  };
}
