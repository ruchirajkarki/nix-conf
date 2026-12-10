# Secrets done right

GitOps says everything goes in Git. Plain secrets must not. A Kubernetes `Secret` is only
**base64**, which anyone can decode. There are three standard ways out.

## 1. Encrypt in Git: sops + age

**age** is a simple modern encryption tool. **sops** encrypts the *values* in YAML or JSON and keeps
the keys readable, so diffs and reviews still make sense:

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: db              # still readable
stringData:
  password: ENC[AES256_GCM,data:3q9...,type:str]   # encrypted
sops:
  age: [...]            # who can decrypt
```

```sh
age-keygen -o key.txt                     # private key: keep it in Bitwarden, never in Git
sops -e -i --age age1abc... secret.yaml   # encrypt in place
SOPS_AGE_KEY_FILE=key.txt sops -d secret.yaml
```

Configure it once per repo with `.sops.yaml`:

```yaml
creation_rules:
  - path_regex: k8s/.*\.yaml
    encrypted_regex: ^(data|stringData)$    # only these fields; metadata stays readable
    age: age1abc...,age1def...              # several recipients: you + the cluster
```

Flux decrypts sops natively. Argo CD needs a plugin (helm-secrets or KSOPS).

## 2. Keep secrets in a manager: External Secrets Operator

Git holds only a *reference*. The operator fetches the value from AWS Secrets Manager, Vault, or
even Bitwarden Secrets Manager, and creates the Kubernetes Secret:

```yaml
kind: ExternalSecret
spec:
  secretStoreRef: { name: aws, kind: ClusterSecretStore }
  data:
    - secretKey: password
      remoteRef: { key: prod/shop/db, property: password }
```

This gives central rotation and audit, with nothing encrypted in Git. That suits larger setups.

## 3. Sealed Secrets

Encrypt with the cluster controller's public key (`kubeseal`). Only that cluster can decrypt. It's
simple, but tied to one cluster.

## When a secret leaks

1. **Rotate (revoke) it first.** Assume it has already been copied. Deleting the commit doesn't
   un-leak it, because forks, clones and caches already have it.
2. Remove it from the code and the index, add the file to `.gitignore`, and rewrite history if the
   repo is public.
3. Prevent it next time: **gitleaks** as a pre-commit hook and in CI.

This is the vault's own rule too: credentials live in Bitwarden, and `Secrets/` holds references only.

---

**Drill:** the Secrets and sops + age categories.
**Labs:** `encrypt-with-sops`, `sops-rules-for-the-repo`, `stop-the-leak`.
