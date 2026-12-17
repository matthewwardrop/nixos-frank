# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{ inputs
, config
, lib
, pkgs
, ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    ./flatpak.nix
    inputs.microsoft-employee.nixosModules.default
  ];

  # Hardware configuration overrides
  fileSystems = {
    "/".options = [ "compress=zstd" ];
    "/home".options = [ "compress=zstd" ];
    "/nix".options = [ "compress=zstd" "noatime" ];
  };
  boot.initrd.luks.devices.cryptroot = {
    device = "/dev/disk/by-uuid/be65aab2-b404-4f79-9810-c968047cfcfd";
    allowDiscards = true;
  };
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      intel-compute-runtime
      intel-vaapi-driver
      libva
      libva-vdpau-driver
    ];
  };

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.loader.efi.canTouchEfiVariables = true;

  # Replaces systemd-boot above
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "frank";

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Los_Angeles";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  # users.users.alice = {
  #   isNormalUser = true;
  #   extraGroups = [ "wheel" ]; # Enable ‘sudo’ for the user.
  #   packages = with pkgs; [
  #     tree
  #   ];
  # };
  users.users.matthew = {
    uid = 1000;
    isNormalUser = true;
    description = "Matthew Wardrop";
    extraGroups = [
      "wheel"
      "networkmanager"
      "tss"
      "docker"
      "audio"
      "libvirtd"
      "dialout"
      "input"
    ];
    packages = [ ];
    shell = pkgs.zsh;
  };
  users.users.mwardrop = {
    uid = 1001;
    isNormalUser = true;
    description = "Matthew Wardrop (MSFT)";
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
      "audio"
      "libvirtd"
      "dialout"
      "input"
      "openvpn"
    ];
    packages = [ ];
    shell = pkgs.zsh;
  };
  users.groups.plugdev = {
    members = [ "matthew" "mwardrop" ];
  };
  users.groups.matthew = {
    gid = 1000;
    members = [ "matthew" ];
  };
  users.groups.mwardrop = {
    gid = 1001;
    members = [ "mwardrop" ];
  };

  programs._1password-gui.polkitPolicyOwners = [ "matthew" "mwardrop" ];
  programs.firefox.enable = true;

  microsoft.employee = {
    enable = true;
    users.mwardrop = "mwardrop@microsoft.com";
    components.msftVpn.tray.enable = true;
    components.azureDevProxy.enable = true;
  };
  services.himmelblau.keyringUnlock = true;

  # Let PipeWire set its own nice level so it never depends on RTKit, whose
  # polkit checks can stall on slow himmelblau group lookups at login.
  security.pam.loginLimits = [
    { domain = "mwardrop"; type = "-"; item = "nice"; value = "-11"; }
  ];


  # programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    brave-origin
    framework-tool
    dbeaver-bin
    vscode-fhs
  ];

  systemd.services.framework-charge-limit = {
    description = "Set Framework battery charge limit";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.framework-tool}/bin/framework_tool --charge-limit 80";
    };
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}
