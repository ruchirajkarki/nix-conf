# How a request finds your server

Type `curl https://shop.example.com/` and five things happen, in order. When something is "down",
the trick is finding **which step** failed.

## 1. DNS: name to IP

Your machine checks `/etc/hosts`, then asks a **resolver** (your router, 1.1.1.1, or Tailscale's
MagicDNS). The resolver walks the DNS tree and returns an answer, then caches it for the record's
**TTL** (time to live).

```sh
dig +short shop.example.com A        # IPv4 address(es)
dig +short shop.example.com AAAA     # IPv6
dig shop.example.com @1.1.1.1        # ask a specific resolver; see the TTL in the answer
```

Common record types: **A** (IPv4), **AAAA** (IPv6), **CNAME** (alias to another name), **MX** (mail),
**TXT** (free text: SPF, ownership proofs), **NS** (which servers are authoritative).

Before moving a site to a new server, lower the TTL to 300 a day early, so the switch spreads in
minutes rather than hours.

## 2. IP routing: reaching the address

IPv4 addresses are 32 bits, written as four numbers. **CIDR** notation gives a network and its size:
`10.0.1.0/24` means "the first 24 bits are fixed", so there are 2^(32-24) = **256 addresses**
(`10.0.1.0` - `10.0.1.255`; 254 usable for hosts).

| CIDR | Addresses | Typical use |
|---|---|---|
| /32 | 1 | one host in a firewall rule |
| /28 | 16 | a tiny subnet |
| /24 | 256 | a LAN or a cloud subnet |
| /16 | 65,536 | a whole VPC |

**Private ranges** (RFC 1918) are never routed on the internet: `10.0.0.0/8`, `172.16.0.0/12`,
`192.168.0.0/16`. Home routers use **NAT** so many private addresses share one public IP.

## 3. TCP: a connection to a port

An IP finds the machine, and a **port** finds the program: 22 SSH, 53 DNS, 80 HTTP, 443 HTTPS,
5432 PostgreSQL. **TCP** sets up a reliable, ordered connection (HTTP and SSH use it). **UDP**
just sends datagrams (DNS and WireGuard use it).

| Symptom | Usually means |
|---|---|
| `Could not resolve host` | DNS (step 1) |
| hangs, then times out | a firewall dropping packets, or wrong IP/route |
| `Connection refused` immediately | host reached, but nothing listens on that port |

On the server, `ss -tulpn` (Linux) shows what is listening on which port.

## 4. TLS, then 5. HTTP

Over the TCP connection, TLS is negotiated (lesson 2), then an HTTP request is sent, and the response
comes back with a **status code**.

---

**Drill:** the Basics and DNS categories.
**Lab:** `plan-subnets`.
