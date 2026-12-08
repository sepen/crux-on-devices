## Disc partitions

```
diskutil list /dev/disk0

(internal, physical):
#: TYPE NAME                   SIZE  IDENTIFIER
0: GUID_partition_scheme  *500.1 GB  disk0
1: EFI NO NAME             536.9 MB  disk0s1
2: Apple_HFS macOS         160.4 GB  disk0s2
3: Apple_Boot Recovery HD  650.0 MB  disk0s3
4: Linux Filesystem        322.1 GB  disk0s4
5: Linux Swap               16.4 GB  disk0s5
```

## Boot procedure

What happens on startup:

Normal power-on:
- macOS boots automatically

Hold ⌥ (Option):
- Boot Picker appears
- Shows:
  - macOS
  - Recovery
  - EFI Boot (for Linux/GRUB)

Linux remains accessible via the Option boot menu


### EFI

Prepare EFI partition

```
sudo prt-get depinst dosfsutils
sudo fsck.fat -a /dev/sda1
sudo fatlabel /dev/sda1 EFI
```

### On MacOS

Set macOS as the default boot using Startup Disk (recommended)

From macOS:
- Open System Preferences → Startup Disk
- Unlock the padlock
- Select macOS as the startup disk
- Click Restart…

This tells the Mac firmware to always boot macOS, skipping GRUB by default.

Alternative method (using Terminal):
- Open Terminal and run:
  ```
  sudo bless --mount /Volumes/macOS --setBoot --verbose
  ```
- Replace macOS with your actual macOS volume name if different.
- This also sets macOS as the default boot target at the firmware level.



### Troubleshoting

Fix grub

```
sepen@imac20:~ $ sudo mount /dev/sda1 /boot/efi
sepen@imac20:~ $ ls -la /boot/efi/
total 28
drwxr-xr-x 6 root root 4096 Jan  1  1970 .
drwxr-xr-x 4 root root 4096 Oct 29 21:56 ..
drwxr-xr-x 4 root root 4096 Nov 17 16:15 .Spotlight-V100
drwxr-xr-x 3 root root 4096 Nov 17 16:15 .Trashes
-rwxr-xr-x 1 root root 4096 Nov 17 16:15 ._.Trashes
drwxr-xr-x 2 root root 4096 Nov 17 16:15 .fseventsd
drwxr-xr-x 5 root root 4096 Nov 17 16:36 EFI
sepen@imac20:~ $ ls -la /boot/efi/EFI/
total 20
drwxr-xr-x 5 root root 4096 Nov 17 16:36 .
drwxr-xr-x 6 root root 4096 Jan  1  1970 ..
drwxr-xr-x 3 root root 4096 Oct 29 22:26 APPLE
drwxr-xr-x 2 root root 4096 Oct 24 11:58 BOOT
drwxr-xr-x 2 root root 4096 Oct 27 18:14 grub
sepen@imac20:~ $ sudo grub-install \
  --target=x86_64-efi \
  --efi-directory=/boot/efi \
  --bootloader-id=grub \
  --recheck
Installing for x86_64-efi platform.
Installation finished. No error reported.
sepen@imac20:~ $ sudo grub-mkconfig -o /boot/grub/grub.cfg
Generating grub configuration file ...
Found linux image: /boot/vmlinuz-6.12.23
Warning: os-prober will not be executed to detect other bootable partitions.
Systems on them will not be added to the GRUB boot configuration.
Check GRUB_DISABLE_OS_PROBER documentation entry.
Adding boot menu entry for UEFI Firmware Settings ...
done
sepen@imac20:~ $ ls -la /boot/efi/EFI/BOOT
total 172
drwxr-xr-x 2 root root   4096 Oct 24 11:58 .
drwxr-xr-x 5 root root   4096 Nov 17 16:36 ..
-rwxr-xr-x 1 root root 167936 Oct 27 18:15 BOOTX64.EFI
sepen@imac20:~ $ sudo cp /boot/efi/EFI/grub/grubx64.efi /boot/efi/EFI/BOOT/BOOTX64.EFI
```


If something happens and the system drops again to grub rescue

You can always repeat:
```
set root=(hd0,gpt4)
set prefix=(hd0,gpt4)/boot/grub
insmod normal
normal
```
