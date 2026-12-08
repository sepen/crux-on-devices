es el sylvania_stock que guardo kirbian y tiene en sourceforge

es el referenciado en este thread
https://web.archive.org/web/20111122075349/http://www.androidtablets.net/forum/sylvania-tablets/18733-source-code.html

hay que ponerle el include/linux/compiler-gcc5.h
- aqui he probado el gcc5 de otro kernel pero peta
- he probado hacer un touch y funciona mejor

y los parches de return_adress.c etc. etc.
```
$ grep -rl "uninitialized_var(" --include='*.c' --include='*.h' . | while read f; do
>     sed -i -E 's/uninitialized_var\(([a-zA-Z_][a-zA-Z0-9_]*)\)/\1/g' "$f"
> done
```
Aunque esta vez no lo arregla todo
```
  ^
init/do_mounts.c:188:1: note: in expansion of macro '__setup'
 __setup("rootdelay=", root_delay_setup);
 ^
  LD      init/mounts.o
  LD      init/built-in.o
  LD      arch/arm/kernel/built-in.o
arch/arm/kernel/armksyms.o: In function `return_address':
armksyms.c:(.text+0x0): multiple definition of `return_address'
arch/arm/kernel/return_address.o:return_address.c:(.text+0x0): first defined here
make[1]: *** [scripts/Makefile.build:297: arch/arm/kernel/built-in.o] Error 1
make: *** [Makefile:884: arch/arm/kernel] Error 2
$ grep -R --exclude='*.o' --exclude='*.ko' "return_address" -n include
include/linux/ftrace.h:290:#  define CALLER_ADDR0 ((unsigned long)__builtin_return_address(0))
include/linux/ftrace.h:291:#  define CALLER_ADDR1 ((unsigned long)__builtin_return_address(1))
include/linux/ftrace.h:292:#  define CALLER_ADDR2 ((unsigned long)__builtin_return_address(2))
include/linux/ftrace.h:293:#  define CALLER_ADDR3 ((unsigned long)__builtin_return_address(3))
include/linux/ftrace.h:294:#  define CALLER_ADDR4 ((unsigned long)__builtin_return_address(4))
include/linux/ftrace.h:295:#  define CALLER_ADDR5 ((unsigned long)__builtin_return_address(5))
include/linux/ftrace.h:296:#  define CALLER_ADDR6 ((unsigned long)__builtin_return_address(6))
include/linux/ftrace.h:298:#  define CALLER_ADDR0 ((unsigned long)__builtin_return_address(0))
include/linux/spinlock_api_smp.h:392:   local_bh_enable_ip((unsigned long)__builtin_return_address(0));
include/linux/spinlock_api_smp.h:416:   local_bh_enable_ip((unsigned long)__builtin_return_address(0));
include/linux/spinlock_api_smp.h:441:   local_bh_enable_ip((unsigned long)__builtin_return_address(0));
include/linux/spinlock_api_smp.h:453:   local_bh_enable_ip((unsigned long)__builtin_return_address(0));
include/linux/kernel.h:58:#define _RET_IP_              (unsigned long)__builtin_return_address(0)
include/linux/timer.h:205:      __timer_stats_timer_set_start_info(timer, __builtin_return_address(0));
include/linux/hrtimer.h:460:    __timer_stats_hrtimer_set_start_info(timer, __builtin_return_address(0));
$
```
Hay que quitar el CONFIG_FTRACE=y, y el UNWIND para que se arregle



El parche para Perl moderno
```
$ sed -i 's/defined(@val)/@val/g' kernel/timeconst.pl
```

Tambien edito el Makefile para quitar lo de ARCH y CROSS_COMPILE

Pero este kernel da mas errores
```
$ make -j1
  CHK     include/linux/version.h
make[1]: 'include/asm-arm/mach-types.h' is up to date.
  CHK     include/linux/utsrelease.h
  SYMLINK include/asm -> include/asm-arm
  CALL    scripts/checksyscalls.sh
  CHK     include/linux/compile.h
  LD      init/built-in.o
init/mounts.o: In function `tty_port_users':
do_mounts_initrd.c:(.text+0x0): multiple definition of `tty_port_users'
init/main.o:main.c:(.text+0xe8): first defined here
make[1]: *** [scripts/Makefile.build:297: init/built-in.o] Error 1
make: *** [Makefile:884: init] Error 2
```
Solucion
```
sed -i 's/^extern inline int tty_port_users/static inline int tty_port_users/' include/linux/tty.h
```



```
) find . -name '*.o' -exec sh -c 'readelf -S "$1" 2>/dev/null | grep -q ".ARM.exidx" && echo "$1"' _ {} \;
./drivers/built-in.o
./drivers/memalloc/built-in.o
./vmlinux.o
```
hay ficheros .bin que vienen con exidx y extab
```
) for f in drivers/memalloc/*.bin; do objcopy --remove-section=.ARM.exidx --remove-section=.ARM.extab "$f" "$f.tmp"; done
```
```
for f in drivers/memalloc/*.bin; do
objcopy \
  --remove-section=.ARM.exidx.init.text \
  --remove-section=.ARM.extab.init.text \
  --remove-section=.rel.ARM.exidx.init.text \
  --remove-section=.ARM.exidx.exit.text \
  --remove-section=.ARM.extab.exit.text \
  --remove-section=.rel.ARM.exidx.exit.text \
  "$f" \
  "$f".tmp && mv "$f".tmp "$f"
done
```

