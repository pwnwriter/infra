{
  lib,
  pkgs,
  theme,
  ...
}:
{
  imports = [ ../../modules/home/theme.nix ];

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.displayManager.autoLogin = {
    enable = true;
    user = "pwn";
  };
  # GDM autologin races getty on tty1 (NixOS/nixpkgs#103746).
  systemd.services."getty@tty1".enable = false;
  systemd.services."autovt@tty1".enable = false;

  environment.gnome.excludePackages = [ pkgs.epiphany ];

  environment.systemPackages = [
    pkgs.google-chrome
    pkgs.llm-agents.chatgpt
    pkgs.llm-agents.claude-desktop
  ];

  xdg.mime.defaultApplications =
    let
      chrome = "google-chrome.desktop";
    in
    {
      "text/html" = chrome;
      "x-scheme-handler/http" = chrome;
      "x-scheme-handler/https" = chrome;
      "x-scheme-handler/about" = chrome;
      "x-scheme-handler/unknown" = chrome;
    };

  programs.dconf.profiles.user.databases = [
    {
      settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = if theme.isDark then "prefer-dark" else "default";
          accent-color = "green";
        };

        # screen on 24/7
        "org/gnome/desktop/session".idle-delay = lib.gvariant.mkUint32 0;
        "org/gnome/desktop/screensaver" = {
          lock-enabled = false;
          idle-activation-enabled = false;
        };
        "org/gnome/desktop/lockdown".disable-lock-screen = true;
        "org/gnome/settings-daemon/plugins/power" = {
          idle-dim = false;
          sleep-inactive-ac-type = "nothing";
          sleep-inactive-battery-type = "nothing";
          power-button-action = "interactive";
        };
      };
    }
  ];
}
