# Swap Setup on SD Card (CRUX 3.8 armhf, imapx200, kernel 2.6.32, 256M RAM)

This document records the swapfile setup on `/var/swap` (4G, on SD card),
persistent `vm.swappiness`, and persistent swap activation via `/etc/fstab`.

## Context

- Kernel: **2.6.32.9** (booted via u-boot on the imapx200 device)
- No `zram` support: zram/compcache is not present/compiled on this
  kernel, so this swapfile on the SD card is currently the **only**
  swap tier available. If zram is added later, it should take
  priority over this swapfile (see Notes at the end).

## 1. Create and enable the swapfile

Already done, kept here for reference:

```sh
sudo dd if=/dev/zero of=/var/swap bs=1M count=4096
sudo chmod 0600 /var/swap
sudo mkswap /var/swap
sudo swapon /var/swap
```

Verify:

```sh
cat /proc/swaps
free -m
```

## 2. Make swappiness persistent (no editor needed)

With only 256M RAM, a low `vm.swappiness` avoids overly aggressive paging
to the (slow) SD card. This appends the setting to `/etc/sysctl.conf`
and applies it immediately:

```sh
grep -q '^vm.swappiness' /etc/sysctl.conf 2>/dev/null && \
  sudo sed -i 's/^vm.swappiness.*/vm.swappiness = 10/' /etc/sysctl.conf || \
  sudo sh -c "echo 'vm.swappiness = 10' >> /etc/sysctl.conf"

sudo sysctl -p /etc/sysctl.conf
```

Verify:

```sh
sysctl vm.swappiness
```

## 3. Make the swapfile persistent via fstab

This appends the swap entry to `/etc/fstab` only if it's not already there:

```sh
grep -q '/var/swap' /etc/fstab || \
  sudo sh -c "echo '/var/swap    none    swap    sw    0 0' >> /etc/fstab"
```

Verify:

```sh
cat /etc/fstab | grep swap
```

## 4. Reboot test

After reboot, confirm swap comes up automatically:

```sh
cat /proc/swaps
free -m
sysctl vm.swappiness
```
