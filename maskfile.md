## update

> Update lock file

```sh
nix flake update
```

## cg [host]

> Collect Garbage on the given host, defaults to this machine

```sh
host=${host:-$(hostname)}
if [ "$host" = "$(hostname)" ]; then
    sudo nix-collect-garbage -d && nix-collect-garbage -d
else
    ssh root@$host 'sudo nix-collect-garbage -d && nix-collect-garbage -d'
fi
```

## test (host)

> Runs `nixos-rebuild test` for .#yutu

```sh
nixos-rebuild test   --target-host root@$host --use-substitutes --flake .#$host
```

## switch (host)

> Runs `nixos-rebuild switch` for the specified host

```sh
nixos-rebuild switch --target-host root@$host --use-substitutes --flake .#$host
```
