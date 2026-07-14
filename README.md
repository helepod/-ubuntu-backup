# Ubuntu workstation backup

Portable configuration snapshot for rebuilding this Ubuntu workstation.

## Update the cloud backup

```bash
cd ~/ubuntu-backup
./backup.sh
git add .
git commit -m "Update workstation backup"
git push
```

## Restore on a clean Ubuntu installation

```bash
git clone git@github.com:helepod/-ubuntu-backup.git ~/ubuntu-backup
cd ~/ubuntu-backup
./restore.sh
```

The repository includes shell/Git/editor preferences, safe desktop settings and
software lists. It intentionally excludes private SSH keys, passwords, browser
profiles, command history, caches and keyrings. Copy secrets separately using an
encrypted password manager or encrypted archive.

`packages/dpkg-all.tsv` is an inventory for reference. Restore installs only the
smaller `apt-manual.txt` list and tolerates packages unavailable on a different
Ubuntu release.
