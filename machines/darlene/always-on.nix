# Always-on Rex host. Stays unlocked: a locked session can't click in its apps.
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

  services.openssh = {
    enable = true;
    # UsePAM is on, so KbdInteractive must go too or passwords still work.
    extraConfig = ''
      PasswordAuthentication no
      KbdInteractiveAuthentication no
      PermitRootLogin no
    '';
  };

  # Needs FileVault off.
  system.defaults.loginwindow.autoLoginUser = "pwnwriter";

  system.defaults.CustomUserPreferences.NSGlobalDomain.NSAppSleepDisabled = true;

  # ByHost pref, which nix-darwin's plain `defaults write` can't reach.
  system.activationScripts.postActivation.text = ''
    launchctl asuser "$(id -u -- pwnwriter)" sudo --user=pwnwriter -- \
      defaults -currentHost write com.apple.screensaver idleTime -int 0
  '';

  launchd.user.agents.rex-app.serviceConfig = {
    ProgramArguments = [
      "/usr/bin/open"
      "-b"
      "com.superlogical.rex"
    ];
    RunAtLoad = true;
  };
}
