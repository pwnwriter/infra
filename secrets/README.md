# secrets

Age-encrypted to one recipient: `~/.local/share/ssh/id_ed25519`
(`agenix@pwnwriter`), which is never committed.

```
id_ed25519  ->  ssh-personal.age  ->  ~/.local/share/ssh/id_rsa
            ->  gpg-personal.age  ->  nothing, import by hand
```

`secrets.nix` is read only when re-encrypting, so a malformed recipient stays
invisible until you add a secret. It sat broken from `deba3e6` to Dec 2026. If
`agenix -e` fails, check it:

```sh
ssh-keygen -l -f <(sed -n 's/.*pwnwriter = "\(.*\)";/\1/p' secrets/secrets.nix)
```

## New machine

```sh
install -d -m 700 ~/.local/share/ssh
install -m 600 /path/to/id_ed25519 ~/.local/share/ssh/id_ed25519

git clone https://github.com/pwnwriter/infra   # https: ssh needs the key
nixos-rebuild switch  --flake .#<host>
darwin-rebuild switch --flake .#<host>

# gpg is decrypted but never imported, and git.nix signs by default on macos
age -d -i ~/.local/share/ssh/id_ed25519 secrets/gpg-personal.age | gpg --import
gpg --list-keys --with-colons A52411EC5582DE3A \
  | awk -F: '/^fpr:/ { print $10 ":6:"; exit }' | gpg --import-ownertrust
```

## Back up the root key

Lose every machine and the `.age` files are unrecoverable. No escrow by design.

```sh
age -p -o bootstrap-key.age ~/.local/share/ssh/id_ed25519
```

## Add a secret

```sh
nix run github:ryantm/agenix -- -e secrets/<name>.age
nix run github:ryantm/agenix -- -r      # after a recipient change
```

Add it to `secrets.nix` and `modules/home/security/agenix.nix`. Name by purpose
(`ssh-personal`, `ssh-work`), not algorithm.

## Weak spots

- `ssh-personal` is RSA 2048; worth rotating to ed25519.
- One recipient means the root key sits on every machine, so any machine's
  compromise is total. Host-key recipients would scope it, but mean moving out
  of home-manager since host keys are root-only.
