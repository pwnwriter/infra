{
  inputs,
  pkgs,
  lib,
  theme,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;

  # Rex (superlogical.com/rex) is a closed beta macOS app installed by hand,
  # like Ghostty was before it, so macOS gets a wrapper around the app's own
  # binary. Linux has a real package in the flake, so it gets that.
  #
  # Rex imports Ghostty and iTerm palettes (the `client.theme.import` action),
  # so the Evergarden palettes in theme.nix feed it unchanged. Render
  # one Ghostty-format theme file per palette:
  #   key = value, and one `palette = N=#rrggbb` line per palette entry.
  renderTheme =
    attrs:
    lib.concatStringsSep "\n" (
      lib.concatLists (
        lib.mapAttrsToList (
          k: v: if builtins.isList v then map (entry: "${k} = ${entry}") v else [ "${k} = ${toString v}" ]
        ) attrs
      )
    )
    + "\n";

  themeFiles = lib.mapAttrs' (
    name: t: lib.nameValuePair "rex/themes/${name}" { text = renderTheme t; }
  ) theme.terminalThemes.themes;

  # Ported from the Ghostty keybinds: cmd+s is a leader, then a vim direction.
  # Action names are the ones the Rex app reports (`rex -C <client> actions`).
  initLua = ''
    -- Managed by nix (rex.nix). Edits here are overwritten.
    -- Reload after a rebuild with: rex config reload

    -- cmd+s leader, then a vim direction. Note that cmd+s starts a sequence,
    -- so it no longer reaches the terminal on its own.
    rex.bind("cmd+s>z", "pane.zoom")
    rex.bind("cmd+s>h", "pane.focus.left")
    rex.bind("cmd+s>j", "pane.focus.down")
    rex.bind("cmd+s>k", "pane.focus.up")
    rex.bind("cmd+s>l", "pane.focus.right")
    rex.bind("cmd+s>\\", "pane.split.right")
    rex.bind("cmd+s>-", "pane.split.down")

    -- cmd+s then tab: back to the tab you came from, the way alt-tab works.
    -- There is no built-in action for this. client.tab.previous is positional
    -- (the tab to the left), not the last one focused. focus_history.reverse
    -- walks this principal's own focus history, and not_window_id stops it
    -- landing back in the tab we are already in. A window is a tab in Rex.
    rex.action{
      name        = "last_tab",
      title       = "Go to Last Tab",
      description = "Focus the tab that had focus before this one",
      category    = "Navigation",
      keywords    = "tab last recent back alt switch toggle",
      run = function(ctx)
        local info = rex.call("session.describe_block", {
          session_id = ctx.session_id,
          block_id   = ctx.block_id,
        })
        local window = info and info.block and info.block.window_id
        if not window then return end
        rex.call("focus_history.reverse", { not_window_id = window })
      end,
    }

    rex.bind("cmd+s>tab", "last_tab")
  '';
  # Rex never puts its CLI on PATH on macOS. Inside a block it exports
  # REX_BIN_DIR and leaves the rest to you; outside one there is nothing at all,
  # because a Mac app cannot write to /usr/local/bin without admin. This wrapper
  # prefers the auto-updating install under Application Support, so it follows
  # the app's own updates, and it is a script rather than a symlink because that
  # path has spaces in it.
  darwinCli = pkgs.writeShellScriptBin "rex" ''
    for candidate in \
      "$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex" \
      "/Applications/Rex Beta.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex" \
      "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"
    do
      [ -x "$candidate" ] && exec "$candidate" "$@"
    done
    echo "rex: no Rex install found (is the app installed?)" >&2
    exit 1
  '';

  # Same locked input the elliot server module uses, so client and server match.
  linuxCli = inputs.rex.packages.${pkgs.stdenv.hostPlatform.system}.rex;
in
{
  home.packages = [ (if isDarwin then darwinCli else linuxCli) ];

  # The binds are cmd+s leader sequences, so the config stays macOS-only.
  xdg.configFile = lib.mkIf isDarwin (
    themeFiles
    // {
      "rex/init.lua".text = initLua;
    }
  );
}
