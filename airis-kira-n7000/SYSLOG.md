## Notes on syslogd and this board's kernel (2.6.32.9)

syslogd defaults to reading kernel messages from /dev/kmsg, an interface
that didn't exist yet in this kernel (added around Linux 3.5, 2012). The
device node is present, but read() on it just fails with EINVAL forever,
and since the message is never consumed, select() keeps reporting it as
ready -- a tight busy loop that pins the CPU at ~90%.

Fix: disable kernel log reading entirely with `-K`. In CRUX, edit
/etc/rc.d/sysklogd and set:

    OPTS="-ss -K"

Then restart the service. Kernel messages are still available via dmesg;
they just won't be duplicated into syslog anymore.
