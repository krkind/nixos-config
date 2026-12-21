{ lib, pkgs, ... }:
with lib.hm.gvariant;
let
  # Edge opens /dev/video* directly and lists every raw IPU6 node, none of
  # which gives a picture; with this feature it asks the camera portal
  # (PipeWire/libcamera) instead. edge://flags no longer shows the toggle.
  # The Flatpak's launcher reads this file and merges the features with
  # its own defaults.
  edgeFlags = pkgs.writeText "edge-flags.conf" ''
    --enable-features=WebRtcPipeWireCamera
  '';
in
{
  imports = [ ];
  dconf.settings = { };

  # A copy, not a home.file link: /nix/store is not visible in the sandbox.
  home.activation.edgeFlags = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run install -Dm644 ${edgeFlags} \
      "$HOME/.var/app/com.microsoft.Edge/config/edge-flags.conf"
  '';
}
