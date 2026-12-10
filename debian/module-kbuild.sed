# Use the paths provided by the external module build.
/^src := @abs_srcdir@$/d
s%@abs_top_builddir@%$(KBUILD_EXTMOD)%g

# Let the caller enable the packaged drivers and select their versions.
s%@ENABLE_(GENERIC|IGB|R8169|TTY|DRIVER_RESOURCE_VERIFYING)@%$(ENABLE_\1)%g
s%@(KERNEL_IGB|KERNEL_R8169)@%$(\1)%g
s%@R8169_IN_SUBDIR@%1%g

# Include optional driver objects only when their sources exist.
s%ifeq \((@HAS_(IGB_XSK|R8169_LEDS)@),1\)%ifneq (\1,)%
s%@HAS_IGB_XSK@%$(wildcard $(src)/igb_xsk-$(KERNEL_IGB)-ethercat.c)%g
s%@HAS_R8169_LEDS@%$(wildcard $(src)/r8169_leds-$(KERNEL_R8169)-ethercat.c)%g

# Disable optional features for this package.
s%@ENABLE_[A-Z0-9_]+@%0%g
s%@(KERNEL_8139TOO|KERNEL_E100|RTAI_MODULE_DIR)@%%g
s%@(RTAI_KERNEL_CFLAGS|XENOMAI_RTDM_CFLAGS)@%%g
