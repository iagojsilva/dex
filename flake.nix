{
  description = "Dex to APK";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05";
  };

  outputs = { nixpkgs, ... }: let 
    system = "x86_64-linux";
  in {
    devShells."${system}".default = let 
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
        config.android_sdk.accept_license = true;
      }; 

      androidSdk = pkgs.androidenv.composeAndroidPackages {
        buildToolsVersions = [ "33.0.2" ];
        platformVersions = [ "33" ];
        abiVersions = [ ];
        includeEmulator = false;
        includeSources = false;
        includeSystemImages = false;
      };

    in pkgs.mkShell {
      buildInputs = [androidSdk.build-tools];
      nativeBuildInputs = [];
      packages = with pkgs; [
        openjdk
        android-tools
        # zipalign
        apksigner
        # apkshell
        apktool
      ]; 

      shellHook = ''
        clear
        export PS1="\[\033[1;32m\][unvoid@nix:\W]\$\[\033[0m\] "
        export ANDROID_BUILD_TOOLS=${androidSdk.androidsdk}
        // TODO: Put fix android.jar
        // TODO: aapt is not on the path
        ANDROID_JAR=$ANDROID_BUILD_TOOLS/libexec/android-sdk/platforms/android-33
        export PATH=$ANDROID_BUILD_TOOLS/bin:$PATH
      '';
    };
  };
}
