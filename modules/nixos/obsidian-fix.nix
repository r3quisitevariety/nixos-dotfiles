{
  nixpkgs.overlays = [
    (final: prev: {
      obsidian = prev.obsidian.override {
        electron = final.electron_44-bin.overrideAttrs (
          finalAttrs: let
            version = "44.11.4";

            tags = {
              x86_64-linux = "linux-x64";
              armv7l-linux = "linux-armv7l";
              aarch64-linux = "linux-arm64";
              aarch64-darwin = "darwin-arm64";
            };
            tag = tags.${final.stdenv.hostPlatform.system};
          in {
            src = final.fetchurl {
              url = "https://github.com/electron/electron/releases/download/v${version}/electron-v${version}-${tag}.zip";
              hash = "sha256-C0zwxA2YXXIFo3NBA7pwi1emxjIef54VzjzjJsjIZOY=";
            };
          }
        );
      };
    })
  ];
}
