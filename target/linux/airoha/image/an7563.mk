define Target/Description
	Build firmware images for Airoha AN7563 (ARMv8 Cortex-A53 running
	in AArch32 mode) based boards.
endef

# The EVB DTS is a bring-up skeleton with no validated Ethernet wiring.
# Keep it out of supported images until its network devices are described.

# ipTIME Ring-BE3600Plus. The stock flash layout is split like the stock
# firmware (FIT at 0x2100, squashfs after it); OpenWrt installs to
# tclinux_slave and the stock firmware stays in tclinux as the fallback.
define Build/iptime-be-kernel
	python3 $(TOPDIR)/scripts/iptime-be-image.py kernel \
		$@ $(1) $(KERNEL_LOADADDR) $@.new
	mv $@.new $@
endef

define Build/iptime-be-webhdr
	python3 $(TOPDIR)/scripts/iptime-be-image.py webhdr $@ $@.new $(1) $(2)
	mv $@.new $@
endef

# Stock dual-image layout: OpenWrt goes to tclinux_slave (bootflag 1), the
# stock firmware stays in tclinux as the fallback.  slot.bin is the stock
# U-Boot slot image (FIP TOC + HDR2 + FIT); factory_16_016.bin adds the
# header the stock web UI expects -- the web UI reads the version from the
# "_16_016" in the file name, matching the installed stock firmware.
define Device/iptime_ring-be3600plus
  DEVICE_VENDOR := ipTIME
  DEVICE_MODEL := Ring BE3600 Plus
  DEVICE_DTS := an7563-iptime_ring-be3600plus
  DEVICE_PACKAGES := kmod-phy-airoha-en8811h kmod-mt7996e \
	kmod-mt7992-23-firmware wpad-basic-mbedtls iw \
	uboot-envtools kmod-leds-gpio \
	kmod-input-gpio-keys-polled
  # NOTE: the netdev LED trigger is built into the kernel
  # (CONFIG_LEDS_TRIGGER_NETDEV=y in the generic config), no kmod needed.
  KERNEL_LOADADDR := 0x80088000
  BLOCKSIZE := 128k
  PAGESIZE := 2048
  KERNEL := kernel-bin | lzma | \
	iptime-be-kernel $$(KDIR)/image-$$(firstword $$(DEVICE_DTS)).dtb
  IMAGES := slot.bin factory_16_016.bin sysupgrade.bin
  IMAGE/slot.bin := append-kernel | pad-to 128k | append-rootfs | pad-rootfs
  IMAGE/factory_16_016.bin := append-kernel | pad-to 128k | append-rootfs | \
	pad-rootfs | iptime-be-webhdr ringbe3p 16_016
  IMAGE/sysupgrade.bin := append-kernel | pad-to 128k | append-rootfs | \
	pad-rootfs | append-metadata
endef
TARGET_DEVICES += iptime_ring-be3600plus
