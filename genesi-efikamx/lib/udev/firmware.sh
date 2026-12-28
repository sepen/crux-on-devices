#!/bin/sh
#
# /lib/udev/firmware.sh: load a firmware file for kernels older than 3.7
#
# udev sets DEVPATH and FIRMWARE

DEV="/sys$DEVPATH"

[ -n "$FIRMWARE" ] && [ -e "$DEV/loading" ] || exit 0

for FILE in "/lib/firmware/$(uname -r)/$FIRMWARE" "/lib/firmware/$FIRMWARE"; do
	if [ -f "$FILE" ]; then
		echo 1 > "$DEV/loading"
		cat "$FILE" > "$DEV/data"
		echo 0 > "$DEV/loading"
		exit 0
	fi
done

# tell the kernel to stop waiting
echo -1 > "$DEV/loading"
exit 1

# End of file
