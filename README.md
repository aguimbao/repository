# repository

Shared repository conventions, also applied here. Import `repository:default` for both files or select `repository:editorconfig` and `repository:gitattributes` independently. The default bundle provides the `repository` capability. No forge-specific integration is required.

For a whole-file `.gitignore`, import `repository:gitignore` (journal entries), `repository:rust` (adds Cargo output), or `repository:nix` (adds development and build output). Rust and Nix import the base themselves. Import both for a Rust flake. Add project patterns through the `repository:gitignore:ignore#patterns` slot. Review existing ignores before adopting: the default bundle deliberately leaves them alone.

Use native imports for development tools. Add `inputs.repository.url = "github:aguimbao/repository";` to a flake with flake-parts and devenv. In the flake-parts module:

```nix
imports = [
  inputs.devenv.flakeModule
  inputs.repository.flakeModules.default
  inputs.repository.flakeModules.rust
];
```

The default provides Git and a digest-pinned devenv devcontainer. Rust adds Cargo, rustc, rustfmt and the `check-rust` formatting script. Both use the consumer's packages. Add project tools to `perSystem.devenv.shells.default.packages`. Commit `flake.lock` independently of the template lock. Enter with `nix develop --impure` so devenv can locate the working directory.

Edit the payloads in the module directories. Run `template-engine plan`, review the diff, then `template-engine apply --expect REVIEW_ID` and `template-engine check`. Commit the generated files and ownership state with the sources.
