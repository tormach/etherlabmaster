#-----------------------------------------------------------------------------
#
#  Copyright (C) 2006-2026  Florian Pose, Ingenieurgemeinschaft IgH
#
#  This file is part of the IgH EtherCAT Master.
#
#  The IgH EtherCAT Master is free software; you can redistribute it and/or
#  modify it under the terms of the GNU General Public License version 2, as
#  published by the Free Software Foundation.
#
#  The IgH EtherCAT Master is distributed in the hope that it will be useful,
#  but WITHOUT ANY WARRANTY; without even the implied warranty of
#  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General
#  Public License for more details.
#
#  You should have received a copy of the GNU General Public License along
#  with the IgH EtherCAT Master; if not, write to the Free Software
#  Foundation, Inc., 51 Franklin St, Fifth Floor, Boston, MA  02110-1301  USA
#
#-----------------------------------------------------------------------------

AC_PREREQ([2.59])

#
# Release procedure
# - Update Ethernet drivers up to release kernel version
# - Write NEWS.md entry with changes since last release
# - Check for complete Doxygen comments
# - Update version number below
# - Update library version info below
# - Check symbol versions in lib/libethercat.map
#
AC_INIT([ethercat], [1.7.0], [fp@igh.de])

#
# Library version info (current:revision:age) for libethercat and
# libfakeethercat, see
# http://www.gnu.org/software/libtool/manual/html_node/ ...
# Updating-version-info.html
#
# - If the library source code has changed at all since the last update, then
#   increment revision (‘c:r:a’ becomes ‘c:r+1:a’).
# - If any interfaces have been added, removed, or changed since the last
#   update, increment current, and set revision to 0.
# - If any interfaces have been added since the last public release, then
#   increment age.
# - If any interfaces have been removed or changed since the last public
#   release, then set age to 0.
#
# History
#
# 1:0:0
#   ecrt_master_sync_reference_clock_to() added.
# 2:0:1
#   SoE requests added
# 3:0:2
#   1.6: Scan progress, EoE IP parameters and state timeout added
# 4:0:3
#   1.7: ecrt_master_sii_caching() and ecrt_slave_config_pdo_mode() added
#
AC_SUBST([LIBETHERCAT_VERSION_INFO], [4:0:3])

AC_CONFIG_AUX_DIR([autoconf])
AM_INIT_AUTOMAKE([-Wall -Wno-override -Werror dist-bzip2 subdir-objects foreign])
m4_ifdef([AM_SILENT_RULES], [AM_SILENT_RULES([yes])])
AC_CONFIG_HEADERS([config.h])
AC_CONFIG_SRCDIR([config.h.in])
AC_CONFIG_MACRO_DIR([m4])
AC_PROG_SED
AC_PROG_MKDIR_P
dnl m4_ifndef([PKG_INSTALLDIR], [m4_fatal([pkgconf or pkg-config not found or too old (`pkg-config --version` must be >= 0.27)])])
PKG_PROG_PKG_CONFIG(0.27)
dnl PKG_INSTALLDIR

#-----------------------------------------------------------------------------
# Global
#-----------------------------------------------------------------------------

AM_PROG_CC_C_O
m4_ifdef([AM_PROG_AR], [AM_PROG_AR])
AC_PROG_CXX
dnl Use LT_INIT instead of AC_PROG_LIBTOOL, if available
m4_ifdef([LT_INIT], [LT_INIT], [AC_PROG_LIBTOOL])

#-----------------------------------------------------------------------------
# Kernel modules
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to build kernel modules])

AC_ARG_ENABLE([kernel],
    AS_HELP_STRING([--enable-kernel],
                   [Enable building kernel modules [default=yes]]),
    [
        case "${enableval}" in
            yes) enablekernel=1
                ;;
            no) enablekernel=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-kernel])
                ;;
        esac
    ],
    [enablekernel=1]
)

if test "x$enablekernel" = "x1"; then
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

AM_CONDITIONAL(ENABLE_KERNEL, test "x$enablekernel" = "x1")
AC_SUBST(ENABLE_KERNEL, [$enablekernel])

#-----------------------------------------------------------------------------
# Linux sources
#-----------------------------------------------------------------------------

if test "x$enablekernel" = "x1"; then

AC_ARG_WITH([linux-dir],
    AS_HELP_STRING([--with-linux-dir=<DIR>],
                   [Linux kernel sources [running kernel]]),
    [
        sourcedir=[$withval]
    ],
    [
        version=[`uname -r`]
        modulesdir=/lib/modules/${version}
        if test \! -d ${modulesdir} || test \! -d ${modulesdir}/build; then
           echo
           AC_MSG_ERROR([Failed to find Linux sources. Use --with-linux-dir!])
        fi
        sourcedir=`cd ${modulesdir}/build && pwd -P`
    ]
)

AC_MSG_CHECKING([for Linux kernel sources])

if test \! -r ${sourcedir}/Makefile; then
    echo
    AC_MSG_ERROR([No Linux kernel sources in $sourcedir])
fi

# Try to get kernel release string
if test -r ${sourcedir}/include/config/kernel.release; then
    kernelrelease=`cat $sourcedir/include/config/kernel.release`
elif test -r ${sourcedir}/.kernelrelease; then
    kernelrelease=`cat $sourcedir/.kernelrelease`
elif test -r ${sourcedir}/include/linux/utsrelease.h; then
    hdr=${sourcedir}/include/linux/utsrelease.h
    kernelrelease=`grep UTS_RELEASE $hdr | cut -d " " -f 3- | tr -d \"`
elif test -r ${sourcedir}/include/linux/version.h; then
    hdr=${sourcedir}/include/linux/version.h
    kernelrelease=`grep UTS_RELEASE $hdr | cut -d " " -f 3- | tr -d \"`
fi

if test -z "$kernelrelease"; then
    echo
    AC_MSG_ERROR([Failed to extract Linux kernel version! Does ${sourcedir} contain prepared kernel sources?])
fi

if test ${kernelrelease%%.*} -gt 2; then
    regex="^[[0-9]]+\.[[0-9]]+"
else
    regex="^[[0-9]]+\.[[0-9]]+\.[[0-9]]+"
fi

# Extract numbers from kernel release
linuxversion=`echo $kernelrelease | grep -oE "$regex"`

AC_SUBST(LINUX_SOURCE_DIR, [$sourcedir])
AC_MSG_RESULT([$LINUX_SOURCE_DIR (Kernel $linuxversion)])

fi

#-----------------------------------------------------------------------------
# Linux module installation subdirectory
#-----------------------------------------------------------------------------

AC_ARG_WITH([module-dir],
    AS_HELP_STRING([--with-module-dir=<DIR>],
                   [Linux module installation dir [default=ethercat]]),
    [moddir=[$withval]],
    [moddir="ethercat"]
)
AC_SUBST(INSTALL_MOD_DIR, [$moddir])

AC_MSG_CHECKING([for Linux modules installation directory])
AC_MSG_RESULT([$INSTALL_MOD_DIR])

#-----------------------------------------------------------------------------
# Native driver resource (de)allocation verifying
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to verify native driver resources])

AC_ARG_ENABLE([driver-resource-verifying],
    AS_HELP_STRING([--enable-driver-resource-verifying],
                   [Verify resource (de-)allocation in native drivers [default=no]]),
    [
        case "${enableval}" in
            yes) enableverifying=1
                ;;
            no) enableverifying=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-driver-resource-verifying])
                ;;
        esac
    ],
    [enableverifying=0]
)

if test "x$enableverifying" = "x1"; then
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

AM_CONDITIONAL(ENABLE_DRIVER_RESOURCE_VERIFYING, test "x$enableverifying" = "x1")
AC_SUBST(ENABLE_DRIVER_RESOURCE_VERIFYING, [$enableverifying])

#-----------------------------------------------------------------------------
# Generic Ethernet driver
#-----------------------------------------------------------------------------

AC_ARG_ENABLE([generic],
    AS_HELP_STRING([--enable-generic],
                   [Build generic Ethernet driver [default=enable-kernel]]),
    [
        case "${enableval}" in
            yes) enablegeneric=1
                ;;
            no) enablegeneric=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-generic])
                ;;
        esac
    ],
    [enablegeneric=$enablekernel]
)

AM_CONDITIONAL(ENABLE_GENERIC, test "x$enablegeneric" = "x1")
AC_SUBST(ENABLE_GENERIC, [$enablegeneric])

#-----------------------------------------------------------------------------
# 8139too driver
#-----------------------------------------------------------------------------

AC_ARG_ENABLE([8139too],
    AS_HELP_STRING([--enable-8139too],
                   [Build 8139too driver [default=no]]),
    [
        case "${enableval}" in
            yes) enable8139too=1
                ;;
            no) enable8139too=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-8139too])
                ;;
        esac
    ],
    [enable8139too=0]
)

AM_CONDITIONAL(ENABLE_8139TOO, test "x$enable8139too" = "x1")
AC_SUBST(ENABLE_8139TOO, [$enable8139too])

AC_ARG_WITH([8139too-kernel],
    AS_HELP_STRING([--with-8139too-kernel=<X.Y.Z>],
                   [8139too kernel (only if differing)]),
    [
        kernel8139too=[$withval]
    ],
    [
        kernel8139too=$linuxversion
    ]
)

if test "x${enable8139too}" = "x1"; then
    AC_MSG_CHECKING([for kernel for 8139too driver])

    kernels=`ls -1 ${srcdir}/devices/ | grep -oE "^8139too-.*-" | cut -d "-" -f 2 | uniq`
    found=0
    for k in $kernels; do
        if test "$kernel8139too" = "$k"; then
            found=1
        fi
    done
    if test $found -ne 1; then
        AC_MSG_ERROR([kernel $kernel8139too not available for 8139too driver!])
    fi

    AC_MSG_RESULT([$kernel8139too])
fi

AC_SUBST(KERNEL_8139TOO, [$kernel8139too])

#-----------------------------------------------------------------------------
# e100 driver
#-----------------------------------------------------------------------------

AC_ARG_ENABLE([e100],
    AS_HELP_STRING([--enable-e100],
                   [Build e100 driver [default=no]]),
    [
        case "${enableval}" in
            yes) enablee100=1
                ;;
            no) enablee100=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-e100])
                ;;
        esac
    ],
    [enablee100=0]
)

AM_CONDITIONAL(ENABLE_E100, test "x$enablee100" = "x1")
AC_SUBST(ENABLE_E100, [$enablee100])

AC_ARG_WITH([e100-kernel],
    AS_HELP_STRING([--with-e100-kernel=<X.Y.Z>],
                   [e100 kernel (only if differing)]),
    [
        kernele100=[$withval]
    ],
    [
        kernele100=$linuxversion
    ]
)

if test "x${enablee100}" = "x1"; then
    AC_MSG_CHECKING([for kernel for e100 driver])

    kernels=`ls -1 ${srcdir}/devices/ | grep -oE "^e100-.*-" | cut -d "-" -f 2 | uniq`
    found=0
    for k in $kernels; do
        if test "$kernele100" = "$k"; then
            found=1
        fi
    done
    if test $found -ne 1; then
        AC_MSG_ERROR([kernel $kernele100 not available for e100 driver!])
    fi

    AC_MSG_RESULT([$kernele100])
fi

AC_SUBST(KERNEL_E100, [$kernele100])

#-----------------------------------------------------------------------------
# e1000 driver
#-----------------------------------------------------------------------------

AC_ARG_ENABLE([e1000],
    AS_HELP_STRING([--enable-e1000],
                   [Build e1000 driver [default=no]]),
    [
        case "${enableval}" in
            yes) enablee1000=1
                ;;
            no) enablee1000=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-e1000])
                ;;
        esac
    ],
    [enablee1000=0]
)

AM_CONDITIONAL(ENABLE_E1000, test "x$enablee1000" = "x1")
AC_SUBST(ENABLE_E1000, [$enablee1000])

AC_ARG_WITH([e1000-kernel],
    AS_HELP_STRING([--with-e1000-kernel=<X.Y.Z>],
                   [e1000 kernel (only if differing)]),
    [
        kernele1000=[$withval]
    ],
    [
        kernele1000=$linuxversion
    ]
)

if test "x${enablee1000}" = "x1"; then
    AC_MSG_CHECKING([for kernel for e1000 driver])

    kernels=`ls -1 ${srcdir}/devices/e1000/ | grep -oE "^e1000_main-.*" | cut -d "-" -f 2 | uniq`
    found=0
    for k in $kernels; do
        if test "$kernele1000" = "$k"; then
            found=1
        fi
    done
    if test $found -ne 1; then
        AC_MSG_ERROR([kernel $kernele1000 not available for e1000 driver!])
    fi

    AC_MSG_RESULT([$kernele1000])
fi

AC_SUBST(KERNEL_E1000, [$kernele1000])

#-----------------------------------------------------------------------------
# e1000e driver
#-----------------------------------------------------------------------------

AC_ARG_ENABLE([e1000e],
    AS_HELP_STRING([--enable-e1000e],
                   [Build e1000e driver [default=no]]),
    [
        case "${enableval}" in
            yes) enablee1000e=1
                ;;
            no) enablee1000e=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-e1000e])
                ;;
        esac
    ],
    [enablee1000e=0]
)

AM_CONDITIONAL(ENABLE_E1000E, test "x$enablee1000e" = "x1")
AC_SUBST(ENABLE_E1000E, [$enablee1000e])

AC_ARG_WITH([e1000e-kernel],
    AS_HELP_STRING([--with-e1000e-kernel=<X.Y.Z>],
                   [e1000e kernel (only if differing)]),
    [
        kernele1000e=[$withval]
    ],
    [
        kernele1000e=$linuxversion
    ]
)

e1000elayout=0

if test "x${enablee1000e}" = "x1"; then
    AC_MSG_CHECKING([for kernel for e1000e driver])

    kernels=`ls -1 ${srcdir}/devices/e1000e/ | grep -oE "^netdev-.*" | cut -d "-" -f 2 | uniq`
    found=0
    for k in $kernels; do
        if test "$kernele1000e" = "$k"; then
            found=1
        fi
    done
    if test $found -ne 1; then
        AC_MSG_ERROR([kernel $kernele1000e not available for e1000e driver!])
    fi

    AC_MSG_RESULT([$kernele1000e])

    # check for e1000e file layout (changed in kernel 3.4 and 3.10)
    AC_MSG_CHECKING([for e1000e source layout])

    file34="${srcdir}/devices/e1000e/80003es2lan-$kernele1000e-ethercat.c"
    file310="${srcdir}/devices/e1000e/ptp-$kernele1000e-ethercat.c"

    if test -r "$file310"; then
        AC_MSG_RESULT([>= 3.10])
        e1000elayout=2
    elif test -r "$file34"; then
        AC_MSG_RESULT([>= 3.4])
        e1000elayout=1
    else
        AC_MSG_RESULT([before 3.4])
    fi

fi

AC_SUBST(KERNEL_E1000E, [$kernele1000e])
AC_SUBST(E1000E_LAYOUT, [$e1000elayout])

#-----------------------------------------------------------------------------
# genet driver
#-----------------------------------------------------------------------------

AC_ARG_ENABLE([genet],
    AS_HELP_STRING([--enable-genet],
                   [Build genet driver for Raspi 4 [default=no]]),
    [
        case "${enableval}" in
            yes) enablegenet=1
                ;;
            no) enablegenet=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-genet])
                ;;
        esac
    ],
    [enablegenet=0]
)

AM_CONDITIONAL(ENABLE_GENET, test "x$enablegenet" = "x1")
AC_SUBST(ENABLE_GENET, [$enablegenet])

AC_ARG_WITH([genet-kernel],
    AS_HELP_STRING([--with-genet-kernel=<X.Y.Z>],
                   [genet kernel (only if differing)]),
    [
        kernelgenet=[$withval]
    ],
    [
        kernelgenet=$linuxversion
    ]
)

if test "x${enablegenet}" = "x1"; then
    AC_MSG_CHECKING([for kernel for genet driver])

    if test ! -f "${srcdir}/devices/genet/bcmgenet-${kernelgenet}-orig.c"; then
        AC_MSG_ERROR([kernel $kernelgenet not available for genet driver!])
    fi

    AC_MSG_RESULT([$kernelgenet])
fi

AC_SUBST(KERNEL_GENET, [$kernelgenet])

#-----------------------------------------------------------------------------
# macb driver
#-----------------------------------------------------------------------------

AC_ARG_ENABLE([macb],
    AS_HELP_STRING([--enable-macb],
                   [Build macb driver for Raspi 5 [default=no]]),
    [
        case "${enableval}" in
            yes) enablemacb=1
                ;;
            no) enablemacb=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-macb])
                ;;
        esac
    ],
    [enablemacb=0]
)

AM_CONDITIONAL(ENABLE_MACB, test "x$enablemacb" = "x1")
AC_SUBST(ENABLE_MACB, [$enablemacb])

AC_ARG_WITH([macb-kernel],
    AS_HELP_STRING([--with-macb-kernel=<X.Y.Z>],
                   [macb kernel (only if differing)]),
    [
        kernelmacb=[$withval]
    ],
    [
        kernelmacb=$linuxversion
    ]
)

if test "x${enablemacb}" = "x1"; then
    AC_MSG_CHECKING([for kernel for macb driver])

    if test ! -f "${srcdir}/devices/macb/macb_main-${kernelmacb}-orig.c"; then
        AC_MSG_ERROR([kernel $kernelmacb not available for macb driver!])
    fi

    AC_MSG_RESULT([$kernelmacb])
fi

AC_SUBST(KERNEL_MACB, [$kernelmacb])

#-----------------------------------------------------------------------------
# igb driver
#-----------------------------------------------------------------------------

AC_ARG_ENABLE([igb],
    AS_HELP_STRING([--enable-igb],
                   [Build igb driver [default=no]]),
    [
        case "${enableval}" in
            yes) enableigb=1
                ;;
            no) enableigb=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-igb])
                ;;
        esac
    ],
    [enableigb=0]
)

AM_CONDITIONAL(ENABLE_IGB, test "x$enableigb" = "x1")
AC_SUBST(ENABLE_IGB, [$enableigb])

AC_ARG_WITH([igb-kernel],
    AS_HELP_STRING([--with-igb-kernel=<X.Y.Z>],
                   [igb kernel (only if differing)]
    ),
    [
        kerneligb=[$withval]
    ],
    [
        kerneligb=$linuxversion
    ]
)

has_igb_xsk=0

if test "x${enableigb}" = "x1"; then
    AC_MSG_CHECKING([for kernel for igb driver])

    if test ! -f "${srcdir}/devices/igb/igb_main-${kerneligb}-orig.c"; then
        AC_MSG_ERROR([kernel $kerneligb not available for igb driver!])
    fi

    AC_MSG_RESULT([$kerneligb])

    AC_MSG_CHECKING([for igb_xsk.c])

    if test -r "${srcdir}/devices/igb/igb_xsk-${kerneligb}-ethercat.c"; then
        AC_MSG_RESULT([yes])
        has_igb_xsk=1
    else
        AC_MSG_RESULT([no])
        has_igb_xsk=0
    fi
fi

AC_SUBST(KERNEL_IGB, [$kerneligb])
AC_SUBST(HAS_IGB_XSK, [$has_igb_xsk])

#-----------------------------------------------------------------------------
# igc driver
#-----------------------------------------------------------------------------

AC_ARG_ENABLE([igc],
    AS_HELP_STRING([--enable-igc],
                   [Build igc driver [default=no]]),
    [
        case "${enableval}" in
            yes) enableigc=1
                ;;
            no) enableigc=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-igc])
                ;;
        esac
    ],
    [enableigc=0]
)

AM_CONDITIONAL(ENABLE_IGC, test "x$enableigc" = "x1")
AC_SUBST(ENABLE_IGC, [$enableigc])

AC_ARG_WITH([igc-kernel],
    AS_HELP_STRING([--with-igc-kernel=<X.Y.Z>],
                   [igc kernel (only if differing)]
    ),
    [
        kerneligc=[$withval]
    ],
    [
        kerneligc=$linuxversion
    ]
)

has_igc_leds=0

if test "x${enableigc}" = "x1"; then
    AC_MSG_CHECKING([for kernel for igc driver])

    if test ! -f "${srcdir}/devices/igc/igc_main-${kerneligc}-orig.c"; then
        AC_MSG_ERROR([kernel $kerneligc not available for igc driver!])
    fi

    AC_MSG_RESULT([$kerneligc])

    AC_MSG_CHECKING([for igc_leds.c])

    if test -r "${srcdir}/devices/igc/igc_leds-${kerneligc}-ethercat.c"; then
        AC_MSG_RESULT([yes])
        has_igc_leds=1
    else
        AC_MSG_RESULT([no])
        has_igc_leds=0
    fi
fi

AC_SUBST(KERNEL_IGC, [$kerneligc])
AC_SUBST(HAS_IGC_LEDS, [$has_igc_leds])

#-----------------------------------------------------------------------------
# r8169 driver
#-----------------------------------------------------------------------------

has_r8169_leds=0

AC_ARG_ENABLE([r8169],
    AS_HELP_STRING([--enable-r8169],
                   [Build r8169 driver [default=no]]),
    [
        case "${enableval}" in
            yes) enable_r8169=1
                ;;
            no) enable_r8169=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-r8169])
                ;;
        esac
    ],
    [enable_r8169=0]
)

AM_CONDITIONAL(ENABLE_R8169, test "x$enable_r8169" = "x1")
AC_SUBST(ENABLE_R8169, [$enable_r8169])

AC_ARG_WITH([r8169-kernel],
    AS_HELP_STRING([--with-r8169-kernel=<X.Y.Z>],
                   [r8169 kernel (only if differing)]),
    [
        kernel_r8169=[$withval]
    ],
    [
        kernel_r8169=$linuxversion
    ]
)

if test "x${enable_r8169}" = "x1"; then
    AC_MSG_CHECKING([for kernel for r8169 driver])

    kernels=`ls -1 ${srcdir}/devices/ | grep -oE "^r8169-.*-" | cut -d "-" -f 2 | uniq`
    kernels_subdir=`ls -1 ${srcdir}/devices/r8169/ | grep -oE "^r8169_main-.*-" | cut -d "-" -f 2 | uniq`
    found=0
    found_subdir=0
    for k in $kernels; do
        if test "$kernel_r8169" = "$k"; then
            found=1
        fi
    done
    for k in $kernels_subdir; do
        if test "$kernel_r8169" = "$k"; then
            found=1
            found_subdir=1
        fi
    done
    if test $found -ne 1; then
        AC_MSG_ERROR([kernel $kernel_r8169 not available for r8169 driver!])
    fi

    AC_SUBST(R8169_IN_SUBDIR, [$found_subdir])
    AC_MSG_RESULT([$kernel_r8169])

    AC_MSG_CHECKING([for r8169_leds.c])

    if test -r "${srcdir}/devices/r8169/r8169_leds-${kernel_r8169}-ethercat.c"; then
        AC_MSG_RESULT([yes])
        has_r8169_leds=1
    else
        AC_MSG_RESULT([no])
        has_r8169_leds=0
    fi
fi

AC_SUBST(KERNEL_R8169, [$kernel_r8169])
AC_SUBST(HAS_R8169_LEDS, [$has_r8169_leds])

#-----------------------------------------------------------------------------
# stmmac-pci and dwmac-intel driver
#-----------------------------------------------------------------------------

enablestmmac=0

AC_ARG_ENABLE([stmmac-pci],
    AS_HELP_STRING([--enable-stmmac-pci],
                   [Build stmmac driver [default=no]]),
    [
        case "${enableval}" in
            yes) enablestmmacpci=1
                 enablestmmac=1
                ;;
            no) enablestmmacpci=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-stmmac])
                ;;
        esac
    ],
    [enablestmmacpci=0]
)

AM_CONDITIONAL(ENABLE_STMMACPCI, test "x$enablestmmacpci" = "x1")
AC_SUBST(ENABLE_STMMACPCI, [$enablestmmacpci])

AC_ARG_ENABLE([dwmac-intel],
    AS_HELP_STRING([--enable-dwmac-intel],
                   [Build dwmac intel driver [default=no]]),
    [
        case "${enableval}" in
            yes) enabledwmacintel=1
                 enablestmmac=1
                ;;
            no) enabledwmacintel=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-stmmac])
                ;;
        esac
    ],
    [enabledwmacintel=0]
)

AM_CONDITIONAL(ENABLE_DWMACINTEL, test "x$enabledwmacintel" = "x1")
AC_SUBST(ENABLE_DWMACINTEL, [$enabledwmacintel])

AM_CONDITIONAL(ENABLE_STMMAC, test "x$enablestmmac" = "x1")
AC_SUBST(ENABLE_STMMAC, [$enablestmmac])

AC_ARG_WITH([stmmac-kernel],
    AS_HELP_STRING([--with-stmmac-kernel=<X.Y.Z>],
                   [stmmac kernel (only if differing)]),
    [
        kernelstmmac=[$withval]
    ],
    [
        kernelstmmac=$linuxversion
    ]
)

if test "x${enablestmmac}" = "x1"; then
    AC_MSG_CHECKING([for kernel for stmmac driver])

    if test ! -f "${srcdir}/devices/stmmac/stmmac-${kernelstmmac}-orig.h"; then
        AC_MSG_ERROR([kernel $kernelstmmac not available for stmmac driver!])
    fi

    AC_MSG_RESULT([$kernelstmmac])

    AC_MSG_CHECKING([for stmmac_est.c])

    if test -r "${srcdir}/devices/stmmac/stmmac_est-${kernelstmmac}-ethercat.c"; then
        AC_MSG_RESULT([yes])
        has_stmmac_est=1
    else
        AC_MSG_RESULT([no])
        has_stmmac_est=0
    fi

    AC_MSG_CHECKING([for stmmac_fpe.c])

    if test -r "${srcdir}/devices/stmmac/stmmac_fpe-${kernelstmmac}-ethercat.c"; then
        AC_MSG_RESULT([yes])
        has_stmmac_fpe=1
    else
        AC_MSG_RESULT([no])
        has_stmmac_fpe=0
    fi

    AC_MSG_CHECKING([for stmmac_vlan.c])

    if test -r "${srcdir}/devices/stmmac/stmmac_vlan-${kernelstmmac}-ethercat.c"; then
        AC_MSG_RESULT([yes])
        has_stmmac_vlan=1
    else
        AC_MSG_RESULT([no])
        has_stmmac_vlan=0
    fi
fi

AC_SUBST(KERNEL_STMMAC, [$kernelstmmac])
AC_SUBST(HAS_STMMAC_EST, [$has_stmmac_est])
AC_SUBST(HAS_STMMAC_FPE, [$has_stmmac_fpe])
AC_SUBST(HAS_STMMAC_VLAN, [$has_stmmac_vlan])

#-----------------------------------------------------------------------------
# CCAT driver
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to build the CCAT driver])

AC_ARG_ENABLE([ccat],
    AS_HELP_STRING([--enable-ccat],
                   [Build CCAT driver [default=no]]),
    [
        case "${enableval}" in
            yes) enableccat=1
                ;;
            no) enableccat=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-ccat])
                ;;
        esac
    ],
    [enableccat=0]
)

if test "x${enableccat}" = "x1"; then
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

AM_CONDITIONAL(ENABLE_CCAT, test "x$enableccat" = "x1")
AC_SUBST(ENABLE_CCAT, [$enableccat])

#-----------------------------------------------------------------------------
# RTAI path (optional)
#-----------------------------------------------------------------------------

AC_ARG_WITH([rtai-dir],
    AS_HELP_STRING([--with-rtai-dir=<DIR>],
                   [RTAI path, for RTDM interface and RTAI examples]),
    [
        rtaidir=[$withval]
        rtai=1
    ],
    [
        rtaidir=""
        rtai=0
    ]
)

AC_MSG_CHECKING([for RTAI path])

if test -z "${rtaidir}"; then
    AC_MSG_RESULT([not specified.])
else
    if test \! -x ${rtaidir}/bin/rtai-config; then
        AC_MSG_ERROR([no RTAI installation found in ${rtaidir}!])
    fi
    AC_MSG_RESULT([$rtaidir])

    rtai_lxrt_cflags=`$rtaidir/bin/rtai-config --lxrt-cflags`
    rtai_lxrt_ldflags=`$rtaidir/bin/rtai-config --lxrt-ldflags`
    rtai_module_dir=`$rtaidir/bin/rtai-config --module-dir`
    rtai_kernel_cflags=`$rtaidir/bin/rtai-config --kernel-cflags`
fi

AC_SUBST(RTAI_DIR, [$rtaidir])
AM_CONDITIONAL(ENABLE_RTAI, test "x$rtai" = "x1")
AC_SUBST(ENABLE_RTAI, [$rtai])

AC_SUBST(RTAI_LXRT_CFLAGS, [$rtai_lxrt_cflags])
AC_SUBST(RTAI_LXRT_LDFLAGS, [$rtai_lxrt_ldflags])
AC_SUBST(RTAI_MODULE_DIR, [$rtai_module_dir])
AC_SUBST(RTAI_KERNEL_CFLAGS, [$rtai_kernel_cflags])

#-----------------------------------------------------------------------------
# Xenomai path (optional)
#-----------------------------------------------------------------------------

AC_ARG_WITH([xenomai-dir],
    AS_HELP_STRING([--with-xenomai-dir=<DIR>],
                   [Xenomai path, for RTDM interface and Xenomai examples]),
    [
        xenomaidir=[$withval]
        xeno=1
    ],
    [
        xenomaidir=""
        xeno=0
    ]
)

AC_ARG_WITH([xenomai-config],
    AS_HELP_STRING([--with-xenomai-config=<CMD>],
                   [Xenomai config invocation [default=xenomai-dir/bin/xeno-config]]),
    [
        xenomaiconfig=[$withval]
    ],
    [
        xenomaiconfig="$xenomaidir/bin/xeno-config"
    ]
)

AC_MSG_CHECKING([for Xenomai path])

if test -z "${xenomaidir}"; then
    AC_MSG_RESULT([not specified.])
else
    if test \! -x ${xenomaiconfig}; then
        AC_MSG_ERROR([no Xenomai installation found in ${xenomaidir}!])
    fi
    AC_MSG_RESULT([$xenomaidir])

    xenomai_ver=`$xenomaiconfig --version`
    xenomai_ver=${xenomai_ver##\"}
    xenomai_ver=${xenomai_ver%%\"}
    echo "xenomai version: " $xenomai_ver

    if test ${xenomai_ver%%.*} -gt 2; then
        xeno_alchemy_cflags=`$xenomaiconfig --skin alchemy --cflags`
        xeno_alchemy_ldflags=`$xenomaiconfig --skin alchemy --auto-init-solib --ldflags`
        xeno_posix_ldflags=`$xenomaiconfig --skin posix --auto-init-solib --ldflags`
        xeno_rtdm_ldflags=`$xenomaiconfig --skin rtdm --auto-init-solib --ldflags`
        xeno_v3=1
        xeno=0
        AC_DEFINE([EC_RTDM_XENOMAI_V3], [1], [Use Xenomai3 RTDM flavour])
    else
        xeno_native_cflags=`$xenomaiconfig --skin native --cflags`
        xeno_native_ldflags=`$xenomaiconfig --skin native --ldflags`
        xeno_posix_ldflags=`$xenomaiconfig --skin posix --ldflags`
        xeno_rtdm_ldflags=`$xenomaiconfig --skin rtdm --ldflags`
    fi

    xeno_posix_cflags=`$xenomaiconfig --skin posix --cflags`
    xeno_rtdm_cflags=`$xenomaiconfig --skin rtdm --cflags`
fi

AC_SUBST(XENOMAI_DIR, [$xenomaidir])
AM_CONDITIONAL(ENABLE_XENOMAI, test "x$xeno" = "x1")
AC_SUBST(ENABLE_XENOMAI, [$xeno])
AM_CONDITIONAL(ENABLE_XENOMAI_V3, test "x$xeno_v3" = "x1")
AC_SUBST(ENABLE_XENOMAI_V3, [$xeno_v3])

AC_SUBST(XENOMAI_ALCHEMY_CFLAGS, [$xeno_alchemy_cflags])
AC_SUBST(XENOMAI_ALCHEMY_LDFLAGS, [$xeno_alchemy_ldflags])
AC_SUBST(XENOMAI_NATIVE_CFLAGS, [$xeno_native_cflags])
AC_SUBST(XENOMAI_NATIVE_LDFLAGS, [$xeno_native_ldflags])
AC_SUBST(XENOMAI_POSIX_CFLAGS, [$xeno_posix_cflags])
AC_SUBST(XENOMAI_POSIX_LDFLAGS, [$xeno_posix_ldflags])
AC_SUBST(XENOMAI_RTDM_CFLAGS, [$xeno_rtdm_cflags])
AC_SUBST(XENOMAI_RTDM_LDFLAGS, [$xeno_rtdm_ldflags])

#-----------------------------------------------------------------------------
# RTDM interface (optional)
#-----------------------------------------------------------------------------

AC_ARG_ENABLE([rtdm],
    AS_HELP_STRING([--enable-rtdm],
                   [Enable RTDM interface, depends on RTAI or Xenomai]),
    [
        case "${enableval}" in
            yes) rtdm=1
                ;;
            no) rtdm=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-rtdm])
                ;;
        esac
    ],
    [rtdm=0]
)

AC_MSG_CHECKING([whether to build RTDM interface])

if test "x${rtdm}" = "x1"; then
    AC_DEFINE([EC_RTDM], [1], [RTDM interface enabled])
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

AM_CONDITIONAL(ENABLE_RTDM, test "x$rtdm" = "x1")
AC_SUBST(ENABLE_RTDM, [$rtdm])

#-----------------------------------------------------------------------------
# Debug interface
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to build the debug interface])

AC_ARG_ENABLE([debug-if],
    AS_HELP_STRING([--enable-debug-if],
                   [Create a debug interface for each master [default=no]]),
    [
        case "${enableval}" in
            yes) dbg=1
                ;;
            no) dbg=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-debug-if])
                ;;
        esac
    ],
    [dbg=0]
)

if test "x${dbg}" = "x1"; then
    AC_DEFINE([EC_DEBUG_IF], [1], [Debug interfaces enabled])
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

AM_CONDITIONAL(ENABLE_DEBUG_IF, test "x$dbg" = "x1")
AC_SUBST(ENABLE_DEBUG_IF, [$dbg])

#-----------------------------------------------------------------------------
# Debug ring
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to build the debug ring])

AC_ARG_ENABLE([debug-ring],
    AS_HELP_STRING([--enable-debug-ring],
                   [Create a debug ring to record frames [default=no]]),
    [
        case "${enableval}" in
            yes) debugring=1
                ;;
            no) debugring=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-debug-ring])
                ;;
        esac
    ],
    [debugring=0]
)

if test "x${debugring}" = "x1"; then
    AC_DEFINE([EC_DEBUG_RING], [1], [Debug ring enabled])
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

#-----------------------------------------------------------------------------
# Ethernet over EtherCAT support
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to build with EoE support])

AC_ARG_ENABLE([eoe],
    AS_HELP_STRING([--enable-eoe],
                   [Enable EoE support [default=yes]]),
    [
        case "${enableval}" in
            yes) eoe=1
                ;;
            no) eoe=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-eoe])
                ;;
        esac
    ],
    [eoe=1]
)

if test "x${eoe}" = "x1"; then
    AC_DEFINE([EC_EOE], [1], [EoE support enabled])
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

AM_CONDITIONAL(ENABLE_EOE, test "x$eoe" = "x1")
AC_SUBST(ENABLE_EOE, [$eoe])

#-----------------------------------------------------------------------------
# CPU timestamp counter support
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to use the CPU timestamp counter])

AC_ARG_ENABLE([cycles],
    AS_HELP_STRING([--enable-cycles],
                   [Use CPU timestamp counter [default=no]]),
    [
        case "${enableval}" in
            yes) cycles=1
                ;;
            no) cycles=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-cycles])
                ;;
        esac
    ],
    [cycles=0]
)

if test "x${cycles}" = "x1"; then
    AC_DEFINE([EC_HAVE_CYCLES], [1], [Use CPU timestamp counter])
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

#-----------------------------------------------------------------------------
# High-resolution timer support
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to use high-resolution timers for scheduling])

AC_ARG_ENABLE([hrtimer],
    AS_HELP_STRING([--enable-hrtimer],
                   [Use high-resolution timer for scheduling [default=no]]),
    [
        case "${enableval}" in
            yes) hrtimer=1
                ;;
            no) hrtimer=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-hrtimer])
                ;;
        esac
    ],
    [hrtimer=0]
)

if test "x${hrtimer}" = "x1"; then
    AC_DEFINE([EC_USE_HRTIMER], [1], [Use hrtimer for scheduling])
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

#-----------------------------------------------------------------------------
# Read alias address from register
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to read alias addresses from registers])

AC_ARG_ENABLE([regalias],
    AS_HELP_STRING([--enable-regalias],
                   [Read alias adresses from register [default=no]]),
    [
        case "${enableval}" in
            yes) regalias=1
                ;;
            no) regalias=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-regalias])
                ;;
        esac
    ],
    [regalias=0]
)

if test "x${regalias}" = "x1"; then
    AC_DEFINE([EC_REGALIAS], [1], [Read alias adresses from register])
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

#-----------------------------------------------------------------------------
# Command-line tool
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to build the command-line tool])

AC_ARG_ENABLE([tool],
    AS_HELP_STRING([--enable-tool],
                   [Build command-line tool [default=yes]]),
    [
        case "${enableval}" in
            yes) tool=1
                ;;
            no) tool=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-tool])
                ;;
        esac
    ],
    [tool=1]
)

if test "x${tool}" = "x1"; then
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

AM_CONDITIONAL(BUILD_TOOL, test "x$tool" = "x1")

#-----------------------------------------------------------------------------
# mailbox gateway server
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to build the mailbox gateway server])

AC_ARG_ENABLE([mbg],
    AS_HELP_STRING([--enable-mbg],
                   [Build mailbox gateway server (default: yes)]),
    [
        case "${enableval}" in
            yes) mbg=1
                ;;
            no) mbg=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-mbg])
                ;;
        esac
    ],
    [mbg=1]
)

if test "x${mbg}" = "x1"; then
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

AM_CONDITIONAL(BUILD_MBG, test "x$mbg" = "x1")

#-----------------------------------------------------------------------------
# Userspace library generation
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to build the userspace library])

AC_ARG_ENABLE([userlib],
    AS_HELP_STRING([--enable-userlib],
                   [Generation of userspace library [default=yes]]),
    [
        case "${enableval}" in
            yes) userlib=1
                ;;
            no) userlib=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-userlib])
                ;;
        esac
    ],
    [userlib=1]
)

if test "x${userlib}" = "x1"; then
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

AM_CONDITIONAL(ENABLE_USERLIB, test "x$userlib" = "x1")

#-----------------------------------------------------------------------------
# Fake Userspace library generation
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to build the fake userspace library])

AC_ARG_ENABLE([fakeuserlib],
    AS_HELP_STRING([--enable-fakeuserlib],
                   [Generation of fake userspace library [default=no]]),
    [
        case "${enableval}" in
            yes) fakeuserlib=1
                ;;
            no) fakeuserlib=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-fakeuserlib])
                ;;
        esac
    ],
    [fakeuserlib=0]
)

if test "x${fakeuserlib}" = "x1"; then
    AC_MSG_RESULT([yes])
    PKG_CHECK_MODULES([RTIPC], [librtipc])
else
    AC_MSG_RESULT([no])
fi

AM_CONDITIONAL(ENABLE_FAKEUSERLIB, test "x$fakeuserlib" = "x1")

#-----------------------------------------------------------------------------
# example programs
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to build the examples])

AC_ARG_ENABLE([examples],
    AS_HELP_STRING([--enable-examples],
                   [Generation of example modules (default: yes)]),
    [
        case "${enableval}" in
            yes) examples=1
                ;;
            no) examples=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-examples])
                ;;
        esac
    ],
    [examples=1]
)

if test "x${examples}" = "x1"; then
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

AM_CONDITIONAL(ENABLE_EXAMPLES, test "x$examples" = "x1")
AC_SUBST(ENABLE_EXAMPLES,[$examples])

#-----------------------------------------------------------------------------
# TTY driver
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to build the tty driver])

AC_ARG_ENABLE([tty],
    AS_HELP_STRING([--enable-tty],
                   [Generation of the ec_tty module [default=no]]),
    [
        case "${enableval}" in
            yes) tty=1
                ;;
            no) tty=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-tty])
                ;;
        esac
    ],
    [tty=0]
)

if test "x${tty}" = "x1"; then
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

AM_CONDITIONAL(ENABLE_TTY, test "x$tty" = "x1")
AC_SUBST(ENABLE_TTY, [$tty])

#-----------------------------------------------------------------------------
# Slave identification wildcards
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to allow identification wildcards])

AC_ARG_ENABLE([wildcards],
    AS_HELP_STRING([--enable-wildcards],
                   [Enable vendor ID / product code wildcards [default=no]]),
    [
        case "${enableval}" in
            yes) wildcards=1
                ;;
            no) wildcards=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-wildcards])
                ;;
        esac
    ],
    [wildcards=0]
)

if test "x${wildcards}" = "x1"; then
    AC_DEFINE([EC_IDENT_WILDCARDS], [1],
        [Use vendor id / product code wildcards])
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

#-----------------------------------------------------------------------------
# Redundancy (number of devices)
#-----------------------------------------------------------------------------

AC_ARG_WITH([devices],
    AS_HELP_STRING([--with-devices=<NUMBER>],
                   [Number of Ethernet devices per master [default=1]]),
    [
        devices=[$withval]
    ],
    [
        devices=1
    ]
)

AC_MSG_CHECKING([for number of Ethernet devices])

if test "${devices}" -lt 1; then
    AC_MSG_ERROR([Number must be greater zero!])
else
    if test "${devices}" -gt 1; then
        AC_MSG_RESULT([$devices (Redundancy enabled)])
    else
        AC_MSG_RESULT([$devices (Redundancy disabled)])
    fi
fi

AC_DEFINE_UNQUOTED([EC_MAX_NUM_DEVICES], $devices,
    [Max. number of Ethernet devices per master])

#-----------------------------------------------------------------------------
# SII assignment
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to assign the SII to PDI])

AC_ARG_ENABLE([sii-assign],
    AS_HELP_STRING([--enable-sii-assign],
                   [Enable SII assignment to PDI [default=yes]]),
    [
        case "${enableval}" in
            yes) siiassign=1
                ;;
            no) siiassign=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-sii-assign])
                ;;
        esac
    ],
    [siiassign=1]
)

if test "x${siiassign}" = "x1"; then
    AC_DEFINE([EC_SII_ASSIGN], [1], [Assign SII to PDI])
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

#-----------------------------------------------------------------------------
# syslog output in realtime context
#-----------------------------------------------------------------------------

AC_MSG_CHECKING([whether to syslog in realtime context])

AC_ARG_ENABLE([rt-syslog],
    AS_HELP_STRING([--enable-rt-syslog],
                   [Enable RT syslog [default=yes]]),
    [
        case "${enableval}" in
            yes) rtsyslog=1
                ;;
            no) rtsyslog=0
                ;;
            *) AC_MSG_ERROR([Invalid value for --enable-rt-syslog])
                ;;
        esac
    ],
    [rtsyslog=1]
)

if test "x${rtsyslog}" = "x1"; then
    AC_DEFINE([EC_RT_SYSLOG], [1], [Output to syslog in RT context])
    AC_MSG_RESULT([yes])
else
    AC_MSG_RESULT([no])
fi

#-----------------------------------------------------------------------------
# init.d support
#-----------------------------------------------------------------------------

AC_ARG_ENABLE([initd],
    AS_HELP_STRING([--enable-initd],
                   [Install /etc/init.d scripts [default=yes]])
)
AM_CONDITIONAL(HAVE_INITD, test "x$enable_initd" != "xno")

#-----------------------------------------------------------------------------
# systemd service support
#-----------------------------------------------------------------------------

AC_ARG_WITH([systemdsystemunitdir],
    AS_HELP_STRING([--with-systemdsystemunitdir=DIR],
                   [Directory for systemd service files]),
    ,
    [with_systemdsystemunitdir=auto]
)

case "${with_systemdsystemunitdir}" in
    yes)
        with_systemdsystemunitdir=$($PKG_CONFIG --variable=systemdsystemunitdir systemd)
        if test "x$with_systemdsystemunitdir" = "x"; then
            AC_MSG_ERROR([systemd support requested but pkg-config unable to query systemd package])
        fi
        ;;
    no)
        with_systemdsystemunitdir=
        ;;
    auto)
        with_systemdsystemunitdir=$($PKG_CONFIG --variable=systemdsystemunitdir systemd)
        ;;
esac

AM_CONDITIONAL(HAVE_SYSTEMD, test "x$with_systemdsystemunitdir" != "x")
AC_SUBST(systemdsystemunitdir, [$with_systemdsystemunitdir])

#-----------------------------------------------------------------------------
# System utilities
#-----------------------------------------------------------------------------

AC_ARG_WITH([kmod-dir],
    AS_HELP_STRING([--with-kmod-dir=<DIR>],
                   [Path to kernel module utilities [default=/sbin]]),
    [kmoddir=[$withval]],
    [kmoddir="/sbin"]
)

AC_MSG_CHECKING([for path to kernel modules])
AC_MSG_RESULT([$kmoddir])
AC_SUBST(kmoddir, [$kmoddir])

AC_ARG_WITH([ip-cmd],
    AS_HELP_STRING([--with-ip-cmd=<CMD>],
                   ['ip' command to use [default=/sbin/ip]]),
    [ipcmd=[$withval]],
    [ipcmd="/sbin/ip"]
)

AC_MSG_CHECKING([for ip command])
AC_MSG_RESULT([$ipcmd])
AC_SUBST(ipcmd, [$ipcmd])

#-----------------------------------------------------------------------------

AC_CONFIG_FILES([
        Doxyfile
        Kbuild
        Makefile
        devices/Kbuild
        devices/Makefile
        devices/ccat/Kbuild
        devices/ccat/Makefile
        devices/e1000/Kbuild
        devices/e1000/Makefile
        devices/e1000e/Kbuild
        devices/e1000e/Makefile
        devices/genet/Kbuild
        devices/genet/Makefile
        devices/igb/Kbuild
        devices/igb/Makefile
        devices/igc/Kbuild
        devices/igc/Makefile
        devices/macb/Kbuild
        devices/macb/Makefile
        devices/r8169/Kbuild
        devices/r8169/Makefile
        devices/stmmac/Kbuild
        devices/stmmac/Makefile
        ethercat.spec
        examples/Kbuild
        examples/Makefile
        examples/dc_rtai/Kbuild
        examples/dc_rtai/Makefile
        examples/dc_user/Makefile
        examples/mini/Kbuild
        examples/mini/Makefile
        examples/rtai/Kbuild
        examples/rtai/Makefile
        examples/rtai_rtdm/Makefile
        examples/rtai_rtdm_dc/Makefile
        examples/tty/Kbuild
        examples/tty/Makefile
        examples/user/Makefile
        examples/xenomai/Makefile
        examples/xenomai_posix/Makefile
        fake_lib/Makefile
        include/Makefile
        lib/Makefile
        lib/libethercat.pc
        master/Kbuild
        master/Makefile
        script/Makefile
        tool/Makefile
        mailbox_gateway/Makefile
        tty/Kbuild
        tty/Makefile
])

AC_OUTPUT

#-----------------------------------------------------------------------------
