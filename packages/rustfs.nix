{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

let
  # TODO: RustFS is still pinned to a pre-1.0 release. When bumping this
  # version, revalidate the process-compose readiness assertion plus the S3
  # contract used by your app.
  version = "1.0.0-beta.8";
  assets = {
    aarch64-darwin = {
      name = "rustfs-macos-aarch64-v${version}.zip";
      hash = "sha256-bYHkFg0pcYGzpDdcaYowQk3rcRgVxptnwqcZsxp6h+0=";
    };
    aarch64-linux = {
      name = "rustfs-linux-aarch64-musl-v${version}.zip";
      hash = "sha256-cAP0UHDsY0+Fwh48Rtz/TSXeIt068/Okod29HOqJUCs=";
    };
    x86_64-darwin = {
      name = "rustfs-macos-x86_64-v${version}.zip";
      hash = "sha256-TufeqZrl3gw4LmZ8D8YkCErjJ1TWIjqfce3g8FfwKDo=";
    };
    x86_64-linux = {
      name = "rustfs-linux-x86_64-musl-v${version}.zip";
      hash = "sha256-gXX8gvI+xK5CvChcMh+H8/4XY9IBwBU3y46ArPpyrq8=";
    };
  };
  asset =
    assets.${stdenvNoCC.hostPlatform.system}
      or (throw "RustFS ${version} has no release asset for ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "rustfs";
  inherit version;

  src = fetchurl {
    url = "https://github.com/rustfs/rustfs/releases/download/${version}/${asset.name}";
    inherit (asset) hash;
  };

  nativeBuildInputs = [ unzip ];

  dontConfigure = true;
  dontBuild = true;

  unpackPhase = ''
    runHook preUnpack

    unzip -q "$src" -d source

    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    rustfs_bin="$(find source -type f -name rustfs | head -n 1)"
    if [ -z "$rustfs_bin" ]; then
      echo "ERROR: RustFS binary not found in release archive." >&2
      find source -maxdepth 3 -type f >&2
      exit 1
    fi

    install -Dm755 "$rustfs_bin" "$out/bin/rustfs"

    runHook postInstall
  '';

  meta = {
    description = "High-performance S3-compatible object storage";
    homepage = "https://rustfs.com";
    license = lib.licenses.asl20;
    mainProgram = "rustfs";
  };
}
