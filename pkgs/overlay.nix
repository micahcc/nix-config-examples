final: prev:
let
  llamaUiAssets = final.fetchurl {
    url = "https://github.com/ggml-org/llama.cpp/releases/download/b13435/llama-b13435-ui.tar.gz";
    hash = "sha256-ZP3LdEJdYm5xcjq6KIsjkbpZnAsiNBcjX7sWY9c4hsQ=";
  };
in
{
  notion-web = final.callPackage ./notion-web.nix { };
  llama-cpp = prev.llama-cpp.overrideAttrs (old: {
    version = "0-unstable-2026-11-30";
    src = final.fetchFromGitHub {
      owner = "ggml-org";
      repo = "llama.cpp";
      rev = "779b413a673d8c05b3be7c7108bf5d5e45841f9b";
      hash = "sha256-kFDoMxzQgVQje7FAvDvS5Qj4YRaeoA2DIa+Jb1OHGB0=";
    };
    nativeBuildInputs = builtins.filter (
      drv:
      !final.lib.hasInfix "npm-config-hook" (final.lib.getName drv)
      && !final.lib.hasPrefix "nodejs" (final.lib.getName drv)
    ) old.nativeBuildInputs;
    preConfigure = "";
    postPatch = (old.postPatch or "") + ''
      mkdir -p ui/apps/chat/dist
      tar -xzf ${llamaUiAssets} -C ui/apps/chat/dist
    '';
    npmDeps = null;
    doCheck = false;
    buildInputs = old.buildInputs ++ [ final.cudaPackages.cuda_nvml_dev ];
    cmakeFlags = old.cmakeFlags ++ [
      "-DLLAMA_BUILD_EXAMPLES=ON"
      "-DGGML_CPU_ALL_VARIANTS=OFF"
      "-DLLAMA_BUILD_COMMIT:STRING=779b413a673d8c05b3be7c7108bf5d5e45841f9b"
      "-DLLAMA_BUILD_NUMBER:STRING=0"
      "-DLLAMA_USE_PREBUILT_UI=ON"
    ];
  });

}
