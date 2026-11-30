{
  python3Packages,
  runCommand,
}:
python3Packages.polars.overrideAttrs (
  finalAttrs: prevAttrs: {
    passthru = builtins.removeAttrs prevAttrs.passthru [ "updateScript" ] // {
      # The full polars test suite is too heavy for three-system CI.
      # dynloading-2 also segfaults loading libazure-core on nixpkgs-unstable
      # 2074cc6; drop it from the list once nixpkgs fixes it.
      tests =
        builtins.removeAttrs prevAttrs.passthru.tests [
          "pytest"
          "dynloading-2"
        ]
        // {
          import =
            let
              pythonEnv = python3Packages.python.withPackages (_: [ finalAttrs.finalPackage ]);
            in
            runCommand "polars-import" { nativeBuildInputs = [ pythonEnv ]; } ''
              python -c 'import polars as pl; df = pl.DataFrame({"a": [1, 2, 3]}); assert df.sum().item() == 6; print(df)'
              touch $out
            '';
        };
    };
  }
)
