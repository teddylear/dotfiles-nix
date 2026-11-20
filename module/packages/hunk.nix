{
  lib,
  stdenvNoCC,
  fetchurl,
}: let
  # Pin the latest release rather than using a mutable /latest/ download URL.
  # Update the version and both hashes from that release's SHA256SUMS together.
  version = "0.25.0";
  releases = {
    aarch64-darwin = {
      target = "darwin-arm64";
      sha256 = "2a577909b478242bc75982be30bc2c5ebf9a0044fc38aad94b111ab7e9a992e0";
    };
    x86_64-darwin = {
      target = "darwin-x64";
      sha256 = "d17f9811242e536fcbc3e7180c58f306e27ef43aad40e2e8bc730088b176c960";
    };
  };
  release = releases.${stdenvNoCC.hostPlatform.system};
in
  stdenvNoCC.mkDerivation {
    pname = "hunk";
    inherit version;

    src = fetchurl {
      url = "https://github.com/modem-dev/hunk/releases/download/v${version}/hunkdiff-${release.target}.tar.gz";
      inherit (release) sha256;
    };

    # Install the standalone release as-is; never compile or modify its executable.
    dontBuild = true;
    dontConfigure = true;
    dontFixup = true;

    installPhase = ''
      runHook preInstall
      mkdir -p "$out/bin"
      cp -R hunk metadata.json skills "$out/bin/"
      chmod +x "$out/bin/hunk"
      runHook postInstall
    '';

    meta = {
      description = "Interactive terminal diff viewer (upstream standalone binary)";
      homepage = "https://github.com/modem-dev/hunk";
      license = lib.licenses.mit;
      mainProgram = "hunk";
      platforms = builtins.attrNames releases;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
    };
  }
