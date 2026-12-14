{
  outputs = { self }: {
    flakeModules.oxfmt = ./oxfmt/flake-module.nix;
    flakeModules.default = {
      perSystem = { pkgs, lib, ... }: {
        devenv.shells.default = {
          packages = [ pkgs.git ];
          devcontainer = {
            enable = lib.mkDefault true;
            settings.updateContentCommand = lib.mkDefault "nix develop --impure --no-update-lock-file -c devenv test";
            settings.image = lib.mkDefault "ghcr.io/cachix/devenv/devcontainer@sha256:124212f0c64aecdfd57acf10c959ae17708afeaf9bd1f7c823f39c5ade20b981";
          };
        };
      };
    };
    flakeModules.rust = {
      perSystem = { pkgs, ... }: {
        devenv.shells.default = {
          packages = [ pkgs.cargo pkgs.rustc pkgs.rustfmt ];
          scripts.check-rust.exec = "cargo fmt --all -- --check";
        };
      };
    };
  };
}
