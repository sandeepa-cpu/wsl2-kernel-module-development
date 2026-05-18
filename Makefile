# Out-of-tree module for the running WSL2 kernel (6.6.114.1-microsoft-standard-WSL2).
KERNEL_SRC := $(CURDIR)/WSL2-Linux-Kernel-6.6
KVER := $(shell uname -r)

obj-m += hello_kernel.o

all: $(KERNEL_SRC)/Module.symvers
	$(MAKE) -C $(KERNEL_SRC) $(KBUILD_FLAGS) M=$(CURDIR) modules
	$(STRIP) -R __versions $(CURDIR)/hello_kernel.ko

# Suppress git "+" suffix so vermagic matches the shipped WSL2 kernel exactly.
KBUILD_FLAGS := LOCALVERSION=

# Keep CONFIG_MODVERSIONS=y in the kernel tree (vermagic must include "modversions").
# Official WSL2 Module.symvers CRCs differ from a local build; strip CRC section after link.
STRIP ?= strip

# Do not depend on .config here: touching .config would force a full vmlinux+modules rebuild.
$(KERNEL_SRC)/Module.symvers:
	@if [ ! -f $(KERNEL_SRC)/Module.symvers ]; then \
		echo "Module.symvers missing; run once in $(KERNEL_SRC): make LOCALVERSION= vmlinux modules"; \
		exit 1; \
	fi

$(KERNEL_SRC)/.config:
	$(error Run: cd $(KERNEL_SRC) && cp ../WSL2-Linux-Kernel/.config.old .config && make olddefconfig)

clean:
	$(MAKE) -C $(KERNEL_SRC) $(KBUILD_FLAGS) M=$(CURDIR) clean

prepare:
	$(MAKE) -C $(KERNEL_SRC) $(KBUILD_FLAGS) modules_prepare

install-link:
	@test -d /lib/modules/$(KVER) || (echo "Missing /lib/modules/$(KVER)"; exit 1)
	ln -sfn $(KERNEL_SRC) /lib/modules/$(KVER)/build
	ln -sfn $(KERNEL_SRC) /lib/modules/$(KVER)/source
	@echo "Linked /lib/modules/$(KVER)/build -> $(KERNEL_SRC)"
