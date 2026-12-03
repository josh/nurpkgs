{
  lib,
  stdenvNoCC,
  fetchzip,
  age-plugin-se,
  testers,
}:
stdenvNoCC.mkDerivation (
  finalAttrs:
  let
    inherit (finalAttrs) version;
    sources = {
      "aarch64-darwin" = fetchzip {
        url = "https://github.com/remko/age-plugin-se/releases/download/v${version}/age-plugin-se-v${version}-macos.zip";
        hash = "sha256-GqV9oRy+2TtgyN8Q8MsDTRe+4SBOP2gOCq8rs+kpHiY=";
      };
      "aarch64-linux" = fetchzip {
        url = "https://github.com/remko/age-plugin-se/releases/download/v${version}/age-plugin-se-v${version}-aarch64-linux.tgz";
        hash = "sha256-ADbBLfUuQ4oJlVaEm2xKvv/c/aClgmCXFRbag2eTkI4=";
      };
      "x86_64-linux" = fetchzip {
        url = "https://github.com/remko/age-plugin-se/releases/download/v${version}/age-plugin-se-v${version}-x86_64-linux.tgz";
        hash = "sha256-TrELBy2XgAy/V4oO55orcL3B73ivPmjmjK7mzPqHHMk=";
      };
    };
  in
  {
    pname = "age-plugin-se";
    version = "0.3.0";

    src = sources.${stdenvNoCC.hostPlatform.system};

    installPhase = ''
      runHook preInstall

      if [ -d $src/usr/bin ]; then
        install -Dm755 $src/usr/bin/age-plugin-se $out/bin/age-plugin-se
      elif [ -f $src/age-plugin-se ]; then
        install -Dm755 $src/age-plugin-se $out/bin/age-plugin-se
      else
        echo "error: age-plugin-se not found in $src" >&2
        exit 1
      fi

      runHook postInstall
    '';

    passthru.tests = {
      version = testers.testVersion {
        package = finalAttrs.finalPackage;
        version = "v${version}";
      };

    };

    meta = {
      inherit (age-plugin-se.meta) description homepage license;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      mainProgram = "age-plugin-se";
      platforms = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
    };
  }
)
