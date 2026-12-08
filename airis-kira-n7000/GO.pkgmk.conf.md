Go, which defaults to GOARM=7 (assumes VFPv3) when GOARM isn't set explicitly.
This board's CPU is an ARM1136/VFP11 core (ARMv6, VFPv1/VFPv2 only, no VFPv3)
A GOARM=7 binary crashes with SIGILL on startup here.

Exporting `GOOS=linux GOARCH=arm GOARM=6` from pkgmk.conf  before the `go build`
step to match this CPU. Any other Go-based port on this board needs the same fix,
since Go gives no build-time warning for the mismatch - the binary just crashes
at runtime.


pkgmk.conf section:
```
# Go defaults to GOARM=7 (assumes VFPv3), but this board's ARM1136/VFP11
# core only has VFPv2 -- a GOARM=7 binary crashes with SIGILL at runtime.
# GOARM=6 matches this CPU (ARMv6 + VFPv1/VFPv2).
export GOOS=linux
export GOARCH=arm
export GOARM=6
```
