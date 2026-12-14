{ self, ... }:
{
  perSystem = { lib, pkgs, ... }:
    let
      configs = [ ".editorconfig" ".oxfmtrc.json" ".oxfmtrc.jsonc" ];
      context = builtins.path {
        name = "oxfmt-context";
        path = self.outPath;
        filter = path: type:
          let relative = lib.removePrefix "${self.outPath}/" path;
          in (type == "directory" && relative == ".devcontainer")
            || (type == "regular" && builtins.elem relative
              (configs ++ map (file: ".devcontainer/${file}") configs));
      };
      format = name: spec:
        if name != ".devcontainer/devcontainer.json" then spec else spec // {
          file = pkgs.runCommand "formatted-devcontainer.json" {
            nativeBuildInputs = [ pkgs.oxfmt ];
          } ''
            cp -R --no-preserve=mode ${context}/. .
            mkdir -p .devcontainer
            cp --no-preserve=mode ${spec.file} ${name}
            oxfmt --write ${name}
            oxfmt --check ${name}
            mv ${name} "$out"
          '';
        };
    in {
      devenv.shells.default.imports = [ {
        config.packages = [ pkgs.oxfmt ];
        # Format the native artifact once for both preview and shell copy.
        options.files = lib.mkOption { apply = lib.mapAttrs format; };
      } ];
    };
}
