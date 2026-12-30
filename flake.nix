{
  description = "Luna desktop for NixOS and KDE Plasma 6";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/a70507a5bf7d2cf17e49402ec3da4471a4d2867d";
    luna = {
      url = "github:jeyjey12347/plasma-xp-overlay/3bdedf5a5e1631abde5b607af9e2a8b4008e125e";
      flake = false;
    };
  };
  outputs = {self, nixpkgs, luna}: let
    pkgs = nixpkgs.legacyPackages.x86_64-linux;
    test = file: pkgs.testers.runNixOSTest (import file {inherit self;});
    theme = pkgs: pkgs.callPackage ./luna.nix {inherit luna;};
  in {
    packages.x86_64-linux.default = theme pkgs;
    nixosModules.default = {pkgs, ...}: import ./desktop.nix {inherit pkgs; assets = theme pkgs;};
    checks.x86_64-linux = {
      boot-gallery = test ./boot-gallery.nix;
      gallery = test ./gallery.nix;
    };
  };
}
