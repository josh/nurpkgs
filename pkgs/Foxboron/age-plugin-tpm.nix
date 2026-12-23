{
  lib,
  fetchFromGitHub,
  age,
  age-plugin-tpm,
  testers,
}:
(age-plugin-tpm.override { inherit age; }).overrideAttrs (
  finalAttrs: previousAttrs: {
    version = "1.1.0";

    src = fetchFromGitHub {
      owner = "Foxboron";
      repo = "age-plugin-tpm";
      tag = "v${finalAttrs.version}";
      hash = "sha256-3z0B9OPdu+/MNoTimNwi1CX5p95iQMY7RjC6fTn+X4U=";
    };

    vendorHash = "sha256-re50EXPfP9pTR8w/4XJ58wWtzMuVBtjf3sHxyt8+UTM=";

    passthru = builtins.removeAttrs previousAttrs.passthru [ "updateScript" ] // {
      tests.version = testers.testVersion {
        package = finalAttrs.finalPackage;
        inherit (finalAttrs) version;
      };
    };

    meta = previousAttrs.meta // {
      # https://github.com/Foxboron/age-plugin-tpm/issues/51
      broken = lib.versionAtLeast age.version "1.4" && lib.versionOlder finalAttrs.version "1.1.0";
    };
  }
)
