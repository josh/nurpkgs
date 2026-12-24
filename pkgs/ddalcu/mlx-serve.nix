{
  lib,
  stdenvNoCC,
  fetchurl,
  nix-update-script,
  runCommand,
  testers,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "mlx-serve";
  version = "26.12.6";

  # Building from source needs Xcode's proprietary Metal compiler
  src = fetchurl {
    url = "https://github.com/ddalcu/mlx-serve/releases/download/v${finalAttrs.version}/mlx-serve-bin-macos-arm64.tar.gz";
    hash = "sha256-D8TN3R/bLshzVoW+OEoV5JkJ3mGG+wXIsXL/3ZNjX98=";
  };

  dontConfigure = true;
  dontBuild = true;

  # The binary finds its dylibs and metallibs in the lib directory beside it
  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/libexec/mlx-serve
    cp -R mlx-serve lib $out/libexec/mlx-serve/
    ln -s $out/libexec/mlx-serve/mlx-serve $out/bin/mlx-serve
    install -Dm644 -t $out/share/doc/mlx-serve LICENSE LICENSE-APACHE-2.0 NOTICE

    runHook postInstall
  '';

  # Keep the Developer ID signatures intact
  dontFixup = true;

  # Older releases used four-digit years, which sort above the current scheme
  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--use-github-releases"
      "--version-regex=^v([0-9]{2}\\.[0-9]+\\.[0-9]+)$"
    ];
  };

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
      command = "HOME=$TMPDIR mlx-serve --version";
    };
    help = runCommand "test-mlx-serve-help" { nativeBuildInputs = [ finalAttrs.finalPackage ]; } ''
      export HOME="$TMPDIR"
      mlx-serve --help
      touch $out
    '';
  };

  meta = {
    description = "Native LLM inference server for Apple Silicon with OpenAI and Anthropic compatible APIs";
    homepage = "https://github.com/ddalcu/mlx-serve";
    changelog = "https://github.com/ddalcu/mlx-serve/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      asl20
      bsd3
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-darwin" ];
    mainProgram = "mlx-serve";
  };
})
