# Text pipelines: the shell's superpower

Unix tools each do one small thing and pass text along. The **pipe** `|` connects one command's
output to the next command's input. Most "what happened on this server?" questions are a five-tool pipeline.

## Streams and redirection

Every process has three streams: **stdin** (0), **stdout** (1) and **stderr** (2).

```sh
cmd > out.txt          # stdout to a file (overwrite)
cmd >> out.txt         # append
cmd 2> err.txt         # stderr only
cmd > all.log 2>&1     # both; the order matters (point stdout first, then stderr at it)
cmd < input.txt        # stdin from a file
echo $?                # exit status of the last command: 0 = success
```

`a && b` runs b only if a succeeded. `a || b` runs b only if a failed.

## The core toolkit

```sh
grep -i error app.log          # lines containing "error", any case
grep -v DEBUG app.log          # lines NOT containing DEBUG
awk '{print $1}' access.log    # first column (whitespace-separated); $NF = last column
awk '$9 >= 500' access.log     # rows where column 9 (HTTP status) >= 500
cut -d: -f1 /etc/passwd        # first field, ":" delimiter
sort | uniq -c | sort -nr      # count identical lines, most common first
head -5 / tail -5              # first / last lines
wc -l                          # count lines
sed -i.bak 's/old/new/g' f     # replace in place, keeping f.bak
xargs                          # turn lines into arguments: ... | xargs rm
```

## The classic: top client IPs from an access log

```sh
awk '{print $1}' access.log | sort | uniq -c | sort -nr | head -3
```

1. `awk` keeps only the IP column.
2. `sort` groups identical IPs together, because `uniq` only merges *adjacent* duplicates.
3. `uniq -c` collapses them and prefixes a count.
4. `sort -nr` sorts numerically, biggest first.
5. `head -3` keeps the top three.

## sed on macOS vs Linux

GNU sed (Linux) takes `sed -i 's/a/b/' f`. BSD sed (macOS) needs `sed -i '' 's/a/b/' f`.
`sed -i.bak 's/a/b/' f` works on **both**, so use it in anything that must run everywhere.

---

**Drill:** the Text category.
**Labs:** `top-ips`, `change-port`.
