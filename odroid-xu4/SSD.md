Read test (~ 170MB/s)
```
❯ sudo hdparm -Tt /dev/sda1

/dev/sda1:
 Timing cached reads:   1726 MB in  2.00 seconds = 863.44 MB/sec
 Timing buffered disk reads: 510 MB in  3.00 seconds = 169.85 MB/sec
```

Write test (~ 120MB/s)
```
sepen@odroid-xu4-armv7l ~
❯ sudo dd if=/dev/zero of=/media/ssd/test bs=1M count=1024 oflag=direct
1024+0 records in
1024+0 records out
1073741824 bytes (1.1 GB, 1.0 GiB) copied, 8.81773 s, 122 MB/s
```

