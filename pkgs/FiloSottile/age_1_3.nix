{
  fetchFromGitHub,
  age,
}:
age.overrideAttrs (
  finalAttrs: previousAttrs: {
    version = "1.3.2";

    src = fetchFromGitHub {
      owner = "FiloSottile";
      repo = "age";
      tag = "v${finalAttrs.version}";
      hash = "sha256-A1VUzovKWxwelSc9/xofBwTfbRil9t75fRavb5p2JlA=";
    };

    vendorHash = "sha256-cNh9U7OjoxewskX/+Ezln+U7p44g2h+Zx1dVKAaK6Ww=";

    passthru = builtins.removeAttrs previousAttrs.passthru [ "updateScript" ];
  }
)
