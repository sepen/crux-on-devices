#!/bin/sh

#
# mountdev.sh - Minimal early userspace init for kernel 2.6.32.9
# Combines mountkernfs + udev startup for SysV systems.
#

PATH=/sbin:/bin:/usr/sbin:/usr/bin

log()
{
    echo "[mountdev] $*"
}

mount_fs()
{
    type="$1"
    target="$2"
    options="$3"

    if mountpoint -q "$target"; then
        return 0
    fi

    mount -t "$type" "$type" "$target" $options
}


############################################
# 1. Mount /proc (required for everything)
############################################
log "Mounting /proc"
mount_fs proc /proc "-o nosuid,nodev,noexec"


############################################
# 2. Mount /sys (required for udev)
############################################
log "Mounting /sys"
mount_fs sysfs /sys "-o nosuid,nodev,noexec"


############################################
# 3. Mount /run (modern Debian userspace base)
############################################
log "Mounting /run"
mount -t tmpfs -o mode=0755,nosuid,noexec tmpfs /run


############################################
# 4. Mount /dev (CRITICAL for udev)
############################################
if grep -Eq '^[^ ]+ /dev (dev)?tmpfs' /proc/mounts; then
    log "/dev already mounted"
else
    log "Mounting /dev tmpfs"
    mount -t tmpfs -o mode=0755,size=10M tmpfs /dev
fi


############################################
# 5. Minimal static nodes (pre-udev)
############################################
log "Creating essential static device nodes"

[ -e /dev/null ]    || mknod -m 666 /dev/null c 1 3
[ -e /dev/zero ]    || mknod -m 666 /dev/zero c 1 5
[ -e /dev/random ]  || mknod -m 444 /dev/random c 1 8
[ -e /dev/urandom ] || mknod -m 444 /dev/urandom c 1 9
[ -e /dev/console ] || mknod -m 600 /dev/console c 5 1
[ -e /dev/tty ]     || mknod -m 666 /dev/tty c 5 0


############################################
# 6. Prepare kernel uevent routing
############################################
log "Disabling legacy uevent_helper"
echo > /sys/kernel/uevent_helper


############################################
# 7. Start udev daemon
############################################
if [ -x /sbin/udevd ]; then
    if ! pidof udevd >/dev/null; then
        log "Starting udevd"
        /sbin/udevd --daemon
    else
        log "udevd already running"
    fi
else
    echo "ERROR: udevd not found"
    exit 1
fi


############################################
# 8. Trigger device population
############################################
if command -v udevadm >/dev/null; then
    log "Triggering uevents"
    udevadm trigger --action=add

    log "Waiting for udev settle"
    udevadm settle
fi


log "mountdev completed successfully"
exit 0
