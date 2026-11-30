{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  go,
  testers,
}:
buildGoModule (finalAttrs: {
  pname = "execonnect";
  version = "0.14.970333642";

  src = fetchFromGitHub {
    owner = "boldsoftware";
    repo = "exe.dev";
    tag = "execonnect/v${finalAttrs.version}";
    hash = "sha256-4f95sGyY94N/bj7XkCm48S/Zjh8SdNgncVsrQ4tZapc=";
  };

  sourceRoot = "${finalAttrs.src.name}/execonnect";

  vendorHash = "sha256-9SkjLWayduBWg9ZFwyQp1GJaRyLhH4+wK/b+OnjWe9o=";

  env.CGO_ENABLED = 0;
  subPackages = [ "cmd/execonnect" ];
  ldflags = [
    "-s"
    "-w"
    "-X github.com/boldsoftware/exe.dev/execonnect.Version=${finalAttrs.version}"
  ];

  checkFlags = lib.optionals stdenv.hostPlatform.isDarwin [
    "-skip=^(TestDaemonFirstCLIAndTerminalAuthFailure|TestEnrollmentRejectionLeavesDaemonUnenrolled)$"
  ];

  passthru = {
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    description = "Connect private HTTP services to exe.dev VMs";
    homepage = "https://exe.dev/docs/integrations-external-connections";
    license = lib.licenses.asl20;
    mainProgram = "execonnect";
    broken = lib.versionOlder go.version "1.27.4";
  };
})
