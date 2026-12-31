{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,

  autoPatchelfHook,
  curl,
  esbuild,
  git,
  jq,
  makeBinaryWrapper,

  runCommand,
  testers,
  writeShellApplication,
}:
let
  manifest = lib.importJSON ./manifest.json;

  platform =
    {
      aarch64-darwin = "darwin-arm64";
      aarch64-linux = "linux-arm64";
      x86_64-linux = "linux-x64";
    }
    .${stdenv.hostPlatform.system}
      or (throw "pi-roam: unsupported system ${stdenv.hostPlatform.system}");

  fetchPiece =
    { file, sha256, ... }:
    fetchurl {
      url = "https://dl.earendil.com/pi-roam/stable/files/${file}";
      inherit sha256;
    };

  # esbuild lists every parent of the files it bundles, and a large store costs it gigabytes of memory
  esbuild' = esbuild.overrideAttrs (
    finalAttrs: _: {
      version = "0.28.2";
      src = fetchFromGitHub {
        owner = "evanw";
        repo = "esbuild";
        tag = "v${finalAttrs.version}";
        hash = "sha256-I1u+9U5Oj/KzxSjCxwyitwSuDKimatkbC3R2OtaUsfM=";
      };
      postPatch = ''
        substituteInPlace internal/fs/fs_real.go --replace-fail \
          'names, canonicalError, originalError := fs.readdir(dir)' \
          'var names []string; if dir != "${builtins.storeDir}" { names, canonicalError, originalError = fs.readdir(dir) }'
      '';
    }
  );
in
stdenv.mkDerivation (finalAttrs: {
  pname = "pi-roam";
  version = manifest.build;

  __structuredAttrs = true;

  src = fetchPiece manifest.pieces.pi-roam;
  sourceRoot = ".";

  node = fetchPiece manifest.pieces.node.${platform};

  # The server deploys the daemon to remote machines, so it needs every system's
  piEnvs = map fetchPiece (lib.attrValues manifest.pieces.piEnv);

  nativeBuildInputs = [
    makeBinaryWrapper
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux autoPatchelfHook;

  buildInputs = lib.optional stdenv.hostPlatform.isLinux (lib.getLib stdenv.cc.cc);

  dontConfigure = true;
  dontBuild = true;

  # The build finds Node, esbuild and the daemons through links to node and pi-env beside node_modules
  installPhase = ''
    runHook preInstall

    build=$out/lib/pi-roam
    mkdir -p $out/bin $build/node $build/pi-env
    cp -R node_modules $build/
    tar -xzf $node -C $build/node
    for piEnv in "''${piEnvs[@]}"; do
      tar -xzf $piEnv -C $build/pi-env
    done
    ln -sf ${lib.getExe esbuild'} $build/node/bin/esbuild

    makeWrapper $build/node/bin/node $out/bin/pi-roam \
      --add-flags $build/node_modules/@earendil-works/pi-roam/dist/pi-roam.js

    runHook postInstall
  '';

  # Keep the macOS signatures intact
  dontStrip = true;
  dontPatchShebangs = true;

  # Only Node links dynamically; the other systems' daemons must stay as they are
  dontAutoPatchelf = true;
  postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
    autoPatchelf $out/lib/pi-roam/node/bin
  '';

  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "update-pi-roam";
    runtimeInputs = [
      curl
      git
      jq
    ];
    text = ''
      manifest=pkgs/earendil-works/pi-roam/manifest.json
      old=$(jq --raw-output .build "$manifest")
      json=$(curl --fail --silent --show-error --location https://dl.earendil.com/pi-roam/stable/manifest.json)
      jq --exit-status '.format == 2' <<<"$json" >/dev/null
      jq . <<<"$json" >"$manifest"
      new=$(jq --raw-output .build "$manifest")

      if [ "''${1-}" = --commit ] && ! git diff --quiet -- "$manifest"; then
        git commit --message "pi-roam: $old -> $new" -- "$manifest"
      fi
    '';
  });

  passthru.tests = {
    help = runCommand "test-pi-roam-help" { nativeBuildInputs = [ finalAttrs.finalPackage ]; } ''
      export HOME="$TMPDIR"
      pi-roam --help
      touch $out
    '';
    # The server only talks to the esbuild version it was released with
    esbuild = testers.testVersion {
      package = esbuild';
      version = lib.head (builtins.match ".*-esbuild-([0-9.]+)-.*" manifest.pieces.node.${platform}.file);
    };
  };

  meta = {
    description = "Shared workspace server for the Pi coding agent";
    homepage = "https://pi.dev/roam";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [
      binaryBytecode
      binaryNativeCode
    ];
    platforms = [
      "aarch64-darwin"
      "aarch64-linux"
      "x86_64-linux"
    ];
    mainProgram = "pi-roam";
  };
})
