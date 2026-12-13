# repository

Shared repository conventions, also applied here. Import `repository:default` for both files or select `repository:editorconfig` and `repository:gitattributes` independently. The default bundle provides the `repository` capability. No forge-specific integration is required.

Edit the payloads in the module directories. Run `template-engine plan`, review the diff, then `template-engine apply --expect REVIEW_ID` and `template-engine check`. Commit the generated files and ownership state with the sources.
