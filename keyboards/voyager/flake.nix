{
  description = "Source-managed ZSA Voyager firmware";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
    in
    {
      packages = nixpkgs.lib.genAttrs systems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "zapp";
          };
          # Voyager uses ARM; omit QMK's unrelated AVR toolchain and flashers.
          qmk = pkgs.qmk.overrideAttrs (old: {
            propagatedBuildInputs = builtins.filter (
              package:
              let
                name = pkgs.lib.getName package;
              in
              !(
                pkgs.lib.hasPrefix "avr-" name
                || builtins.elem name [
                  "avrdude"
                  "bootloadhid"
                  "dfu-programmer"
                  "wb32-dfu-updater"
                  "teensy-loader-cli"
                ]
              )
            ) old.propagatedBuildInputs;
          });
          firmware = pkgs.stdenvNoCC.mkDerivation {
            pname = "voyager-dotfiles";
            version = "firmware25-8ba779f";
            src = pkgs.fetchgit {
              url = "https://github.com/zsa/qmk_firmware.git";
              rev = "8ba779f0b1e80795363d3be2d1ada32d73802165";
              hash = "sha256-0H1ySYCUh1VBAlzEtkWVLenhHg/SzjtLcHzvS0a+/4E=";
              fetchSubmodules = true;
            };
            nativeBuildInputs = [
              qmk
              pkgs.gnumake
              pkgs.git
              pkgs.gcc-arm-embedded
              pkgs.python3
            ];
            dontConfigure = true;
            dontFixup = true;
            buildPhase = ''
              runHook preBuild
              export QMK_HOME="$PWD"
              export XDG_CONFIG_HOME="$TMPDIR/config"
              mkdir -p keyboards/zsa/voyager/keymaps/dotfiles
              cp ${./keymap}/* keyboards/zsa/voyager/keymaps/dotfiles/
              make -j"$NIX_BUILD_CORES" zsa/voyager:dotfiles SKIP_GIT=yes SKIP_VERSION=yes
              runHook postBuild
            '';
            installPhase = ''
              runHook preInstall
              mkdir -p "$out"
              cp zsa_voyager_dotfiles.bin "$out/voyager.bin"
              runHook postInstall
            '';
          };
        in
        {
          default = firmware;
          zapp = pkgs.zapp;
        }
      );
    };
}
