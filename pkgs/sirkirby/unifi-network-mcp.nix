{
  lib,
  stdenv,
  python3Packages,
  fetchFromGitHub,
  nix-update-script,
  runCommand,
}:
let
  version = "0.62.2";

  src = fetchFromGitHub {
    owner = "sirkirby";
    repo = "unifi-mcp";
    tag = "network/v${version}";
    hash = "sha256-aQjoEc6IxaR8iqtok2S1kNrxRoZfcNnJ/OBQ8oZjmJs=";
  };

  # Upstream pins aiounifi exactly, so an update that moves the pin fails the
  # runtime dependency check until this follows.
  aiounifi = python3Packages.aiounifi.overridePythonAttrs (
    {
      version = "95";
      src = fetchFromGitHub {
        owner = "Kane610";
        repo = "aiounifi";
        tag = "v95";
        hash = "sha256-fnD2y/eG+47o3c8MeCw67qq2/+WCcSmQzprrvenTdGY=";
      };
      postPatch = ''
        substituteInPlace pyproject.toml \
          --replace-fail "setuptools==84.0.0" "setuptools" \
          --replace-fail "wheel==0.48.0" "wheel"
      '';
    }
    // lib.optionalAttrs stdenv.hostPlatform.isDarwin {
      # Binds port 8443, which concurrent builds share on macOS
      disabledTests = [ "test_websocket" ];
    }
  );

  # The workspace libraries come from the same tree, so their version floors
  # say nothing here. nixpkgs trails the multidict and pydantic floors.
  pythonRelaxDeps = [
    "multidict"
    "pydantic"
    "unifi-core"
    "unifi-mcp-shared"
  ];

  build-system = with python3Packages; [
    hatch-vcs
    hatchling
  ];

  unifi-core = python3Packages.buildPythonPackage {
    pname = "unifi-core";
    inherit version;

    pyproject = true;

    inherit src;
    sourceRoot = "${src.name}/packages/unifi-core";

    inherit build-system pythonRelaxDeps;

    dependencies = with python3Packages; [
      aiohttp
      aiounifi
      multidict
      pydantic
      pyyaml
    ];

    env.SETUPTOOLS_SCM_PRETEND_VERSION = version;

    pythonImportsCheck = [ "unifi_core.network" ];
  };

  unifi-mcp-shared = python3Packages.buildPythonPackage {
    pname = "unifi-mcp-shared";
    inherit version;

    pyproject = true;

    inherit src;
    sourceRoot = "${src.name}/packages/unifi-mcp-shared";

    inherit build-system pythonRelaxDeps;

    dependencies =
      with python3Packages;
      [
        anyio
        click
        cryptography
        jsonschema
        mcp
        multidict
        omegaconf
        pydantic-settings
        pyjwt
        python-dotenv
        python-multipart
        pyyaml
        starlette
        unifi-core
      ]
      ++ mcp.optional-dependencies.cli;

    env.SETUPTOOLS_SCM_PRETEND_VERSION = version;

    pythonImportsCheck = [ "unifi_mcp_shared" ];
  };
in
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "unifi-network-mcp";
  inherit version;

  pyproject = true;

  inherit src;
  sourceRoot = "${src.name}/apps/network";

  inherit build-system pythonRelaxDeps;

  dependencies = with python3Packages; [
    aiohttp
    aiounifi
    anyio
    click
    cryptography
    jsonschema
    mcp
    multidict
    omegaconf
    pydantic-settings
    pyjwt
    python-dotenv
    python-multipart
    pyyaml
    starlette
    typing-extensions
    unifi-core
    unifi-mcp-shared
  ];

  env.SETUPTOOLS_SCM_PRETEND_VERSION = version;

  pythonImportsCheck = [ "unifi_network_mcp" ];

  # Other packages in the repository push Network releases out of the
  # ten-entry release feed.
  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version=stable"
      "--use-github-releases"
      "--version-regex=^network/v([0-9][0-9.]*)$"
    ];
  };

  passthru.tests = {
    # TODO: Add --version test

    no-transport =
      runCommand "test-unifi-network-mcp-no-transport"
        { nativeBuildInputs = [ finalAttrs.finalPackage ]; }
        ''
          export HOME="$TMPDIR" UNIFI_NETWORK_HOST=127.0.0.1 UNIFI_NETWORK_API_KEY=test
          export UNIFI_MCP_STDIO_ENABLED=false
          status=0
          unifi-network-mcp 2>stderr || status=$?
          cat stderr
          [ "$status" -eq 2 ]
          grep -F "nothing would serve" stderr
          touch $out
        '';
  };

  meta = {
    description = "MCP server for UniFi Network";
    homepage = "https://github.com/sirkirby/unifi-mcp";
    license = lib.licenses.mit;
    mainProgram = "unifi-network-mcp";
    platforms = lib.platforms.all;
  };
})
