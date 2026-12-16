# One entry per host: the single source of truth for what each machine is.
#
#   icon   Nerd Font codepoint, hex. Spelled as a number so the glyph stays
#          auditable instead of being an invisible private-use character.
#   style  a palette name from modules/home/theme.nix.
#   label  what the machine is, for anything that wants prose.
#
# Consumed by modules/home/shell/starship.nix (the prompt's host mark).
{
  darlene = {
    icon = "F108"; # desktop
    style = "snow";
    label = "Mac Mini";
  };

  whiterose = {
    icon = "F109"; # laptop
    style = "purple";
    label = "MacBook M4";
  };

  elliot = {
    icon = "F120"; # terminal — the box the shells live on
    style = "blue";
    label = "Precision 7740";
  };

  tyrell = {
    icon = "F2DB"; # microchip
    style = "cherry";
    label = "RTX 4060 laptop";
  };

  dom = {
    icon = "F233"; # server
    style = "orange";
    label = "Ubuntu server";
  };
}
