# eyo replaces eza (ls), zoxide (cd jumps), fzf (Ctrl+R), direnv +
# nix-direnv (.envrc, `use flake` cached and GC-rooted) and yazi (eyo open).
# The module installs the prebuilt release binary: nothing compiles.
{ lib, ... }:
{
  programs.eyo = {
    enable = true;
    enableZshIntegration = true;
    history = true; # Ctrl+R: eyo's history picker (⏎ runs, → edits, ⇥ scope)
    jumpCommand = "cd"; # like zoxide's --cmd cd: `cd foo` jumps, `cdi` picks
    cdFunction = "y"; # like yazi's `y`: eyo open, then cd to where you quit
    lsAliases = true; # ls = eyo, ll = eyo -l
  };

  home.shellAliases = {
    la = "eyo -a";
    lt = "eyo tree";
  };

  # Ctrl+Y: the file manager, as yazi's key was; you land where you quit.
  # A widget rather than typing `y`, so nothing lands in the history.
  # After eyo's own init (1500), which defines `y` and binds Ctrl+R.
  programs.zsh.initContent = lib.mkOrder 1600 ''
    _eyo_open_widget() {
      y </dev/tty
      zle reset-prompt
    }
    zle -N _eyo_open_widget
    bindkey -M emacs '^Y' _eyo_open_widget
    bindkey -M viins '^Y' _eyo_open_widget
    bindkey -M vicmd '^Y' _eyo_open_widget
  '';
}
