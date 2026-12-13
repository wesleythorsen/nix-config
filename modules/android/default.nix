{
  # androidenv refuses to evaluate until the SDK licence is accepted in the
  # system nixpkgs config (home-manager uses useGlobalPkgs, so it can't set it).
  flake.modules.darwin.android = {
    nixpkgs.config.android_sdk.accept_license = true;
  };

  flake.modules.homeManager.android =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    let
      cfg = config.android;
      androidComposition = pkgs.androidenv.composeAndroidPackages {
        platformVersions = [ "35" ];
        # AGP 8.7 defaults to build-tools 34; the nix store SDK is read-only,
        # so Gradle can't download a missing one itself.
        buildToolsVersions = [
          "34.0.0"
          "35.0.0"
        ];
        includeEmulator = false;
        includeSystemImages = false;
        includeNDK = false;
      };
      sdkRoot = "${androidComposition.androidsdk}/libexec/android-sdk";
    in
    {
      options.android = {
        enable = lib.mkEnableOption "Enable Android development (JDK + SDK)";
      };

      config = lib.mkMerge [
        # selecting this feature enables it (overridable per host)
        { android.enable = lib.mkDefault true; }

        (lib.mkIf cfg.enable {
          # sets JAVA_HOME
          programs.java = {
            enable = true;
            package = pkgs.jdk17;
          };

          home.sessionVariables = {
            ANDROID_HOME = sdkRoot;
            ANDROID_SDK_ROOT = sdkRoot;
          };
        })
      ];
    };
}
