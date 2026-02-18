This is a script for convertinng pdf to json, you can follow the below steps to do the same on archlinux

```bash
sudo pacman -Sy poppler grep sed coreutils
```

```bash
git clone https://github.com/backtovedas/bash-extractor
cd bash-extractor
```

```bash
chmod +x extract_contacts.sh
```

```bash
./extract_contacts.sh extracted.txt hr-mails
```
