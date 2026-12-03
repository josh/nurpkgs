{
  fetchFromGitHub,
  age,
  nix-update-script,
}:
age.overrideAttrs (
  finalAttrs: previousAttrs: {
    version = "1.4.0";

    src = fetchFromGitHub {
      owner = "FiloSottile";
      repo = "age";
      tag = "v${finalAttrs.version}";
      hash = "sha256-nigbTdhVWlG9Hc6zuMg2Fdxub3AxMul9YIlV1yGhKtA=";
    };

    vendorHash = "sha256-cNh9U7OjoxewskX/+Ezln+U7p44g2h+Zx1dVKAaK6Ww=";

    passthru = previousAttrs.passthru // {
      updateScript = nix-update-script {
        extraArgs = [
          "--override-filename"
          "pkgs/FiloSottile/age.nix"
        ];
      };
    };
  }
)
