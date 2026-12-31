{
  lib,
  stdenv,
  fetchurl,

  autoPatchelfHook,
  clang,
  curl,
  git,
  jq,
  lld,
  makeBinaryWrapper,

  runCommand,
  testers,
  writeShellApplication,
}:
let
  manifest = lib.importJSON ./manifest.json;

  platform =
    {
      aarch64-darwin = "macos-arm64";
      aarch64-linux = "linux-arm64";
      x86_64-linux = "linux-x86_64";
    }
    .${stdenv.hostPlatform.system} or (throw "blood: unsupported system ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation (finalAttrs: {
  pname = "blood";
  inherit (manifest) version;

  __structuredAttrs = true;

  # The compiler is written in Blood, so building from source needs a release binary anyway
  src = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${finalAttrs.version}/blood-${finalAttrs.version}-${platform}.tar.gz";
    sha256 = manifest.sha256.${platform};
  };
  sourceRoot = ".";

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
    makeBinaryWrapper
  ];

  buildInputs = lib.optional stdenv.hostPlatform.isLinux (lib.getLib stdenv.cc.cc);

  dontConfigure = true;
  dontBuild = true;

  # blood finds std-store in the directory of its own executable
  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/libexec/blood
    cp -R blood blood-dev std-store share $out/libexec/blood/
    install -Dm644 -t $out/share/doc/blood LICENSE README.md THIRD-PARTY-NOTICES.md UNICODE-LICENSE.txt
  ''
  + (
    if stdenv.hostPlatform.isLinux then
      ''
        for program in blood blood-dev; do
          makeWrapper $out/libexec/blood/$program $out/bin/$program \
            --set-default BLOOD_CC ${lib.getExe clang} \
            --suffix PATH : ${
              lib.makeBinPath [
                git
                lld
              ]
            }
        done
      ''
    else
      # Blood always links with Xcode's tools on macOS
      ''
        ln -s $out/libexec/blood/{blood,blood-dev} $out/bin/
      ''
  )
  + ''

    runHook postInstall
  '';

  # std-store is sealed against these exact files
  dontStrip = true;
  dontPatchELF = true;
  dontPatchShebangs = true;

  # Blood identifies itself by its ELF build ID, which patching keeps, but checks std-store's library byte for byte
  dontAutoPatchelf = true;
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    autoPatchelf $out/libexec/blood/blood $out/libexec/blood/blood-dev
  '';

  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "update-blood";
    runtimeInputs = [
      curl
      git
      jq
    ];
    text = ''
      manifest=pkgs/anomalyco/blood/manifest.json
      old=$(jq --raw-output .version "$manifest")
      sums=$(curl --fail --silent --show-error --location https://github.com/anomalyco/blood/releases/latest/download/SHA256SUMS.txt)
      json=$(jq --raw-input --slurp '
        [scan("([0-9a-f]{64}) [ *]blood-([0-9.]+)-(linux-x86_64|linux-arm64|macos-arm64)\\.tar\\.gz\n")]
        | if length == 3 and (map(.[1]) | unique | length) == 1 and (map(.[2]) | unique | length) == 3 then
            { version: .[0][1], sha256: (map({ (.[2]): .[0] }) | add) }
          else
            error("expected one release with three archives")
          end
      ' <<<"$sums")
      printf '%s\n' "$json" >"$manifest"
      new=$(jq --raw-output .version "$manifest")

      if [ "''${1-}" = --commit ] && ! git diff --quiet -- "$manifest"; then
        git commit --message "blood: $old -> $new" -- "$manifest"
      fi
    '';
  });

  passthru.tests = {
    version = testers.testVersion {
      package = finalAttrs.finalPackage;
      command = "HOME=$TMPDIR blood --version";
    };
    hello = runCommand "test-blood-hello" { nativeBuildInputs = [ finalAttrs.finalPackage ]; } (
      ''
        export HOME="$TMPDIR"
        blood new hello
        cd hello
      ''
      # Nix builds can't rely on Xcode, which native code needs on macOS
      + (
        if stdenv.hostPlatform.isDarwin then
          ''
            blood test --engine vm
          ''
        else
          ''
            blood test
            blood run | tee output
            grep --fixed-strings --line-regexp "hello from hello" output
          ''
      )
      + ''
        touch $out
      ''
    );
  };

  meta = {
    description = "Compiler and tools for the Blood programming language";
    homepage = "https://blood-lang.org";
    changelog = "https://github.com/anomalyco/blood/releases/tag/v${finalAttrs.version}";
    license = with lib.licenses; [
      mit
      unicode-30
    ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
    mainProgram = "blood";
  };
})
