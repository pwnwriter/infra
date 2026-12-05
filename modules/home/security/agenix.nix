{ config, ... }:
{
  age = {
    identityPaths = [
      "${config.xdg.dataHome}/ssh/id_ed25519"
    ];

    secrets = {
      ssh-personal = {
        file = ../../../secrets/ssh-personal.age;
        path = "${config.xdg.dataHome}/ssh/id_rsa";
      };
      gpg-personal = {
        file = ../../../secrets/gpg-personal.age;
      };
    };
  };
}
