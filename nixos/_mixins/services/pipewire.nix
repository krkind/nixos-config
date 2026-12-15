{ desktop, lib, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    alsa-utils
    pulseaudio
    pulsemixer
    # pw-jack: run JACK clients against PipeWire on demand
    pipewire.jack
    qpwgraph
  ] ++ lib.optionals (desktop != null) [
    pavucontrol
  ];

  security.rtkit.enable = true;
  services = {
    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };
  };
}
