# Permissions and users

Every file has an **owner**, a **group**, and three sets of permission bits: for the owner, the group,
and everyone else (others).

```
$ ls -l deploy.sh secret.env
-rwxr-x--- 1 subash devops  812 Dec 10 09:00 deploy.sh
-rw------- 1 subash subash   64 Dec 10 09:00 secret.env
 └┬┘└┬┘└┬┘
 owner group others
```

| Bit | On a file | On a directory |
|---|---|---|
| `r` read (4) | read contents | list names inside |
| `w` write (2) | change contents | create/delete files inside |
| `x` execute (1) | run it as a program | enter it (`cd`) and reach files inside |

## Octal: the numbers in `chmod`

Add the bits for each of owner, group and others: `rwx` = 4+2+1 = **7**, `r-x` = **5**, `rw-` = **6**, `r--` = **4**.

| chmod | Means | Typical use |
|---|---|---|
| `755` | rwxr-xr-x | programs, scripts, directories everyone may enter |
| `644` | rw-r--r-- | ordinary files, configs that aren't secret |
| `640` | rw-r----- | config readable by the service's group only |
| `600` | rw------- | secrets: SSH private keys, `.env` files, tokens |
| `700` | rwx------ | private directories like `~/.ssh` |

The symbolic form changes one part: `chmod u+x script.sh`, `chmod go-rwx secret.env`.

## Owners and groups

```sh
sudo chown -R www-data:www-data /srv/site   # owner:group, recursively
id                                          # your uid, gid and groups
sudo -u postgres psql                       # run one command as another user
```

Services run as their own unprivileged user (`www-data`, `postgres`), so a bug in one can't read
everything else. When a service gets "permission denied", check three things: who it runs as
(`ps aux`), who owns the file (`ls -l`), and whether *every directory on the path* has `x` for that user.

## sudo and root

`root` can do anything, including destroying the system. Use `sudo` for one command at a time, and
never "just run the whole script as root" to make an error go away. On your servers, you log in as
`subash` and reach for `sudo` only when a change truly needs it.

---

**Drill:** the Permissions category.
**Lab:** `lock-down-secrets`.
