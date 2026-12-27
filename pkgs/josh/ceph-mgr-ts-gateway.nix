{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
  runCommand,
}:
buildGoModule (finalAttrs: {
  pname = "ceph-mgr-ts-gateway";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "josh";
    repo = "ceph-mgr-ts-gateway";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Ac/yd2H2M3VSOyCtHcqM4cBkKOWnoVnFHYLFiyx+c4M=";
  };

  vendorHash = null;

  env.CGO_ENABLED = 0;
  ldflags = [
    "-s"
    "-w"
  ];

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=stable" ]; };

  passthru.tests = {
    help =
      runCommand "test-ceph-mgr-ts-gateway-help" { nativeBuildInputs = [ finalAttrs.finalPackage ]; }
        ''
          ceph-mgr-ts-gateway --help
          touch $out
        '';
  };

  meta = {
    description = "Tailscale gateway to Ceph manager service endpoints";
    homepage = "https://github.com/josh/ceph-mgr-ts-gateway";
    license = lib.licenses.mit;
    mainProgram = "ceph-mgr-ts-gateway";
  };
})
