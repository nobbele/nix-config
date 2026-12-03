{ ... }:
{
    den.default.homeManager = {
        home.stateVersion = "26.05";

        nixpkgs.config.allowUnfree = true;
        nixpkgs.config.android_sdk.accept_license = true;
    };
}
