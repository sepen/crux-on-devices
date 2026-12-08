# System tuning

- [Swap on the SD card](#swap-on-the-sd-card)
- [syslogd at 90% CPU](#syslogd-at-90-cpu)


## Swap on the SD card

With 256 MB of RAM the device needs swap. The 2.6.32.9 kernel has no zram, so
a 4 GB swapfile on the SD card is the only option. If zram is added later, give
it a higher priority than the swapfile.

```sh
sudo dd if=/dev/zero of=/var/swap bs=1M count=4096
sudo chmod 0600 /var/swap
sudo mkswap /var/swap
sudo swapon /var/swap
```

Enable it at boot in `/etc/fstab`:

```
/var/swap    none    swap    sw    0 0
```

Keep `vm.swappiness` low so it does not page to the slow SD card too eagerly.
In `/etc/sysctl.conf`:

```
vm.swappiness = 10
```

Apply it with `sudo sysctl -p /etc/sysctl.conf`, and after a reboot check
`cat /proc/swaps`, `free -m` and `sysctl vm.swappiness`.


## syslogd at 90% CPU

`syslogd` reads kernel messages from `/dev/kmsg`, which this kernel does not
implement yet (it arrived around Linux 3.5). The node exists, but `read()`
fails with `EINVAL` forever; the message is never consumed, so `select()`
keeps reporting it ready and syslogd spins at about 90% CPU.

Turn off kernel log reading with `-K` in `/etc/rc.d/sysklogd`:

```sh
OPTS="-ss -K"
```

Kernel messages are still in `dmesg`; they just no longer go to syslog.
