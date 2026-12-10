# SSH like a pro

SSH gives you an encrypted shell on a remote machine, plus file copy and tunnels. You use it every
day with `ssh ktm`. Here's what's underneath.

## Keys, not passwords

A key pair is a **private key** (stays on your machine, mode 600, never shared) and a **public key**
(`.pub`, safe to put on servers).

```sh
ssh-keygen -t ed25519 -C "ruchi@mac"     # ed25519: modern, short, fast. Prefer it over RSA.
ssh-copy-id subash@ktm                   # appends your .pub to ~/.ssh/authorized_keys on ktm
ssh-keygen -l -f ~/.ssh/id_ed25519.pub   # fingerprint, to compare with what a server shows
```

Once key login works, servers should disable password login (`PasswordAuthentication no` in
`sshd_config`).

## ~/.ssh/config: name your hosts

```
Host ktm
  HostName ktm.tailc74ba3.ts.net
  User subash
  IdentityFile ~/.ssh/id_ed25519

Host bastion
  HostName 203.0.113.10
  User ops

Host app
  HostName 10.0.1.5        # private IP, only reachable from the bastion
  User deploy
  ProxyJump bastion        # hop through bastion automatically
```

The first matching value wins for each setting, so put specific `Host` blocks before a `Host *`
default. Your `home/ssh.nix` generates this file for all four machines.

`ssh -G app` prints the final settings ssh would use, without connecting. It's the way to debug a
config.

## Tunnels

```sh
ssh -L 5432:localhost:5432 gorkha   # your localhost:5432 -> gorkha's localhost:5432
ssh -J bastion app                  # one-off jump, same as ProxyJump
```

A local forward (`-L`) lets you reach a database or admin page that listens only on the server's
loopback, without opening a firewall port.

## Copying files

```sh
scp file.txt ktm:/tmp/                    # one-off copy
rsync -avz --delete site/ gorkha:/srv/site/   # sync only the changes; --delete mirrors removals
```

---

**Drill:** the SSH category.
**Labs:** `make-a-deploy-key`, `jump-host-config`.
