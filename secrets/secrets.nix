# Private key: ~/.local/share/ssh/id_ed25519. See README.md.
let
  pwnwriter = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILr9GKvky8ax9BbqV0TfWcpk31km7VUurniTttZPdfiS agenix@pwnwriter";
in
{
  "ssh-personal.age".publicKeys = [ pwnwriter ];
  "gpg-personal.age".publicKeys = [ pwnwriter ];
}
