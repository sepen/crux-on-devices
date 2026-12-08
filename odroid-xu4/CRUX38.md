## Prepare 3.8

### eMMC 8G

Partitions:
```
Disk /dev/sda: 7.28 GiB, 7818182656 bytes, 15269888 sectors
Disk model: Mass-Storage
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: dos
Disk identifier: 0x3cedfd53

Device     Boot    Start      End  Sectors  Size Id Type
/dev/sda1           2048   264191   262144  128M  c W95 FAT32 (LBA)
/dev/sda2         264192 10749951 10485760    5G 83 Linux
/dev/sda3       10749952 15269887  4519936  2.2G 82 Linux swap / Solaris
```


```
curl -O https://git.crux.nu/system/crux-rootfs/releases/download/3.8/crux-3.8-armhf.rootfs.tar.xz
sudo mount /dev/sda2 /mnt
sudo tar -C /mnt -xvf crux-3.8-armhf.rootfs.tar.xz
...
```

```
sudo mount /dev/sda1 /mnt
ls -1 /mnt/
boot.ini
exynos5422-odroidxu4.dtb
zImage
```

## First boot

```
curl https://git.crux.nu/crux-arm/odroidxu4-arm/raw/branch/3.8/odroidxu4-arm.rsync | tee /etc/ports/odroidxu4-arm.rsync
ports -u
```



## Zram

/etc/rc.d/zram


## Fan Controls

The ODROID-XU4’s official fan control logic exists only in Hardkernel’s 3.10 and 4.x kernels.
Those kernels include a custom driver with a real fan curve designed specifically for the XU4.

When you use mainline kernels (5.x, 6.x, 6.6 LTS, etc.), the XU4 does not use Hardkernel’s driver.
Instead, the kernel exposes the fan as a generic pwm-fan device under:
```
/sys/devices/platform/pwm-fan/
```

This driver is very simple: it does not know the XU4, it has no fan curve, and it only provides:
- pwm1
- pwm1_enable
- temperature readings from thermal zones

Because of this, on modern kernels the fan speed is calculated with a generic formula instead of XU4-specific logic. That is why you ca see PWM values like 120-140 even at low temperatures.

To achieve proper control on kernels 5.x/6.x, you must use:
- manual PWM control, or
- fancontrol (lm-sensors pwmconfig), or
- your own fan daemon watching thermal zones.




Create `/etc/rc.d/fancontrol`

Make it executable:
```
chmod +x /etc/rc.d/fancontrol
```

Add to /etc/rc.conf:
```
SERVICES=(syslogd fancontrol net crond)
```

My custom `~/.bashrc` functions
```
__cputemp() {
  local temp
  temp=$(cat /sys/devices/virtual/thermal/thermal_zone2/temp 2>/dev/null)
  if [ -z "$temp" ]; then
    echo "N/A"
  else
    temp=$((temp / 1000))
    echo "${temp}°C"
  fi
}

__fanspeed() {
  local pwm
  pwm=$(cat /sys/devices/platform/pwm-fan/hwmon/hwmon0/pwm1 2>/dev/null)
  if [ -z "$pwm" ]; then
    echo "N/A"
  else
    echo "${pwm} (PWM)"
  fi
}

cpufan() {
  echo "CPU Temp: $(__cputemp) | Fan Speed: $(__fanspeed)"
}
```

