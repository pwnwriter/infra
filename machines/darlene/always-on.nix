# darlene: the always-on box. Rex host, and where agent apps are left running.
# A locked session can't click inside its own apps, so it stays unlocked.
_: {
  power = {
    sleep = {
      computer = "never";
      display = "never";
      harddisk = "never";
    };
    restartAfterPowerFailure = true;
    restartAfterFreeze = true;
  };

  # Remote Login, so the other machines can ssh in and rebuild. Keys only:
  # UsePAM is on, so KbdInteractive must go too or passwords still work.
  services.openssh = {
    enable = true;
    extraConfig = ''
      PasswordAuthentication no
      KbdInteractiveAuthentication no
      PermitRootLogin no
    '';
  };

  # Needs FileVault off; FileVault blocks auto-login.
  system.defaults.loginwindow.autoLoginUser = "pwnwriter";

  # App Nap throttles apps with no visible window. Read at launch.
  system.defaults.CustomUserPreferences.NSGlobalDomain.NSAppSleepDisabled = true;

  # Never screen-saver, so it never locks itself. ByHost pref, which
  # nix-darwin's plain `defaults write` can't reach.
  system.activationScripts.postActivation.text = ''
    launchctl asuser "$(id -u -- pwnwriter)" sudo --user=pwnwriter -- \
      defaults -currentHost write com.apple.screensaver idleTime -int 0
  '';

  # Bundle id, not app name: survives "Rex Beta.app" being renamed.
  launchd.user.agents.rex-app.serviceConfig = {
    ProgramArguments = [
      "/usr/bin/open"
      "-b"
      "com.superlogical.rex"
    ];
    RunAtLoad = true;
  };
}
