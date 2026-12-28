# Krkinds Work Computer
{ config, lib, pkgs, inputs, ... }:

{
  imports = [
    ../_mixins/services/tailscale.nix
    ../_mixins/services/syncthing.nix
    ../_mixins/services/flatpak.nix
    ../_mixins/services/pipewire.nix
    ../_mixins/virt
    ../_mixins/streaming
  ];

  # Overrides for virt (specifically windows 11 support)
  virtualisation = {
    libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        swtpm.enable = true;
      };
    };
  };

  environment.etc = {
    "ovmf/edk2-x86_64-secure-code.fd" = {
      source = config.virtualisation.libvirtd.qemu.package + "/share/qemu/edk2-x86_64-secure-code.fd";
    };

    "ovmf/edk2-i386-vars.fd" = {
      source = config.virtualisation.libvirtd.qemu.package + "/share/qemu/edk2-i386-vars.fd";
    };
  };

  hardware.bluetooth.enable = true; # enables support for Bluetooth
  # hardware.bluetooth.powerOnBoot = true; # powers up the default Bluetooth controller on boot

  # Bootloader.
  boot.loader.systemd-boot.enable = true;

  boot.initrd.availableKernelModules = [ "xhci_pci" "thunderbolt" "vmd" "nvme" "usb_storage" "sd_mod" "rtsx_pci_sdmmc" ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" "rndis_host" "cdc_ether" ];
  boot.extraModulePackages = [ ];

  # iPhone: usbmuxd handles pairing and USB tethering via the ipheth driver,
  # which NetworkManager then uses. Photos show up in Files through gvfs'
  # gphoto2 monitor, which only sees the phone's PTP interface once
  # libgphoto2's udev rules tag it with ID_GPHOTO2.
  #
  # The NixOS module leaves out usbmuxd's own udev rules, so the kernel binds
  # the phone in config 1 and usbmuxd's switch to config 4 races the
  # re-enumeration, wedging the daemon until it is restarted. Upstream's rules
  # park the phone in config 0 on plug-in so usbmuxd switches it cleanly.
  services.usbmuxd.enable = true;
  programs.gphoto2.enable = true;

  # The IPU6 webcam (ov02c10) only produces an image through libcamera, which
  # PipeWire already exposes as "Built-in Front Camera". The 32 raw ISYS
  # capture nodes the ipu6 driver registers are unusable on their own, so keep
  # WirePlumber from listing them as cameras. The rule runs before the device
  # is opened, so it can only match udev-derived properties, not api.v4l2.cap.*.
  services.pipewire.wireplumber.extraConfig."50-hide-ipu6-raw" = {
    "monitor.v4l2.rules" = [
      {
        matches = [ { "device.product.name" = "ipu6"; } ];
        actions.update-props."device.disabled" = true;
      }
    ];
  };

  services.envfs.enable = true;
  services.printing.enable = true;

  fileSystems."/" =
    { device = "/dev/disk/by-uuid/d92095ff-a062-4c6f-8022-bac98f45e96d";
      fsType = "ext4";
    };

  fileSystems."/boot" =
    { device = "/dev/disk/by-uuid/F256-A388";
      fsType = "vfat";
      options = [ "fmask=0077" "dmask=0077" ];
    };

  swapDevices =
    [ { device = "/dev/disk/by-uuid/bd16cd13-cca1-4346-a7e1-adca8a3643d7"; }
    ];

  # Enables DHCP on each ethernet and wireless interface. In case of scripted networking
  # (the default) this is the recommended approach. When using systemd-networkd it's
  # still possible to use this option, but it's recommended to use it in conjunction
  # with explicit per-interface declarations with `networking.interfaces.<interface>.useDHCP`.
  networking.useDHCP = lib.mkDefault true;
  # networking.interfaces.wlp0s20f3.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  # hardware.enableRedistributableFirmware = true;

  # In order for VSCode remote to work
  programs.nix-ld.enable = true;
  # programs.talon.enable = true;

  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "segger-jlink"
    "segger-ozone"
  ];

  nixpkgs.config.segger-jlink.acceptLicense = true;

  services.udev.packages = [ pkgs.segger-jlink config.services.usbmuxd.package ];

  assertions = [
    {
      assertion = pkgs.unstable.kicad.version == "10.0.9";
      message = "Expected pkgs.unstable.kicad.version to be 10.0.9, got ${pkgs.unstable.kicad.version}; update nixpkgs-unstable pin or adjust this assertion.";
    }
  ];

  environment.systemPackages = with pkgs; [
    android-tools
    libimobiledevice
    ifuse
    # segger-jlink-headless ships only libjlinkarm + udev rules; the full
    # package is what provides JLinkExe/JLinkGDBServer/JFlash etc.
    segger-jlink
    # SEGGER names the commander `JLinkExe`; expose a lowercase `jlink` so
    # flashing scripts can call it by that name.
    (runCommandLocal "jlink-alias" { } ''
      mkdir -p $out/bin
      ln -s ${segger-jlink}/bin/JLinkExe $out/bin/jlink
    '')
    segger-ozone
    # obs-studio
    # remmina
    unstable.kicad
    # kicad
    # prusa-slicer
    # reaper
    # Chromium opens /dev/video* directly and lists every raw IPU6 node; with
    # this feature it asks the camera portal (PipeWire/libcamera) instead.
    (symlinkJoin {
      name = "teams-for-linux-pipewire-camera";
      paths = [ unstable.teams-for-linux ];
      nativeBuildInputs = [ makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/teams-for-linux \
          --add-flags "--enable-features=WebRtcPipeWireCamera"
      '';
    })
    # yabridge
    # yabridgectl
    # wineWowPackages.unstable
    # winetricks
    # tuxguitar
    # moonlight-qt
    # linuxPackages.usbip
    # wakeonlan
    # distrobox
    # samba
    meld
    unstable.claude-code
    inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default
    zellij
    git-lfs
    signal-desktop
    mqtt-explorer
    (pkgs.python3.withPackages (ps: with ps; [ pyserial python-lsp-server ]))
  ];

  nixpkgs.config.permittedInsecurePackages = [
    # Bundled Qt4 that the (non-headless) segger-jlink GUI tools link against.
    # Version-pinned upstream; bump alongside the segger-jlink version.
    "segger-jlink-qt4-970"
  ];

  # Creates the wireshark group and a dumpcap wrapper only its members can run.
  programs.wireshark = {
    enable = true;
    package = pkgs.wireshark;
  };
}
