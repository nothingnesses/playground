{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

let
  version = "26.3.1";
  assets = {
    x86_64-linux = {
      name = "node-v${version}-linux-x64.tar.xz";
      hash = "sha256-VWRxgOSuWP/qoylOiapKvafDcd+9ZLRMvbAimAF3quA=";
    };
  };
  asset =
    assets.${stdenv.hostPlatform.system}
      or (throw "Node.js ${version} has no configured release asset for ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  pname = "nodejs";
  inherit version;

  src = fetchurl {
    url = "https://nodejs.org/dist/v${version}/${asset.name}";
    inherit (asset) hash;
  };

  # Prebuilt upstream binaries are dynamically linked against a generic glibc;
  # autoPatchelfHook rewrites their interpreter and rpath for this system.
  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out"
    cp -r ./* "$out/"

    runHook postInstall
  '';

  meta = {
    description = "Event-driven I/O framework for the V8 JavaScript engine (upstream prebuilt binary)";
    homepage = "https://nodejs.org";
    license = lib.licenses.mit;
    mainProgram = "node";
    platforms = lib.attrNames assets;
  };
}
