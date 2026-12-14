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

The default starts the Dev Container through the project's flake, not the image's standalone `devenv` CLI. Commit `.devcontainer/devcontainer.json` for discovery. Preview it before shell entry (which overwrites the file) by exposing devenv's existing artifact in your `perSystem` module:

```nix
packages.devcontainer = config.devenv.shells.default.files.".devcontainer/devcontainer.json".file;
```

Compare `nix build --no-update-lock-file --no-link --print-out-paths .#devcontainer`'s output file with the checkout in CI. Do not separately template it.

For projects using oxfmt, also import `inputs.repository.flakeModules.oxfmt`. It adds the consumer's `pkgs.oxfmt` to the shell and formats that native artifact before copy or preview, using its repository-relative path. Supported configuration: defaults or tracked regular `.editorconfig`, `.oxfmtrc.json` and `.oxfmtrc.jsonc` files at the root and in `.devcontainer/`. Projects using executable configs or other inputs need their own integration. Keep normal formatting checks enabled. Recheck the internal `files` interface when upgrading devenv.

Edit the payloads in the module directories. Run `template-engine plan`, review the diff, then `template-engine apply --expect REVIEW_ID` and `template-engine check`. Commit the generated files and ownership state with the sources.
