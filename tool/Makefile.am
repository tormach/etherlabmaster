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
#  ---
#
#  vim: syntax=automake
#
#-----------------------------------------------------------------------------

EXTRA_DIST =

bin_PROGRAMS = ethercat

ethercat_SOURCES = \
	Command.cpp \
	CommandAlias.cpp \
	CommandCStruct.cpp \
	CommandConfig.cpp \
	CommandCrc.cpp \
	CommandData.cpp \
	CommandDebug.cpp \
	CommandDomains.cpp \
	CommandDownload.cpp \
	CommandFoeRead.cpp \
	CommandFoeWrite.cpp \
	CommandGraph.cpp \
	CommandMaster.cpp \
	CommandPcap.cpp \
	CommandPdos.cpp \
	CommandRegRead.cpp \
	CommandRegWrite.cpp \
	CommandRegReadWrite.cpp \
	CommandRescan.cpp \
	CommandSdos.cpp \
	CommandSiiCaching.cpp \
	CommandSiiRead.cpp \
	CommandSiiWrite.cpp \
	CommandSlaves.cpp \
	CommandSoeRead.cpp \
	CommandSoeWrite.cpp \
	CommandStates.cpp \
	CommandUpload.cpp \
	CommandVersion.cpp \
	CommandXml.cpp \
	DataTypeHandler.cpp \
	FoeCommand.cpp \
	MasterDevice.cpp \
	NumberListParser.cpp \
	SdoCommand.cpp \
	SoeCommand.cpp \
	main.cpp \
	sii_crc.cpp

if ENABLE_EOE
ethercat_SOURCES += CommandEoe.cpp CommandIp.cpp
else
EXTRA_DIST += CommandEoe.cpp CommandIp.cpp
endif

noinst_HEADERS = \
	Command.h \
	CommandAlias.h \
	CommandCStruct.h \
	CommandConfig.h \
	CommandCrc.h \
	CommandData.h \
	CommandDebug.h \
	CommandDomains.h \
	CommandDownload.h \
	CommandFoeRead.h \
	CommandFoeWrite.h \
	CommandGraph.h \
	CommandMaster.h \
	CommandPcap.h \
	CommandPdos.h \
	CommandRegRead.h \
	CommandRegWrite.h \
	CommandRegReadWrite.h \
	CommandRescan.h \
	CommandSdos.h \
	CommandSiiCaching.h \
	CommandSiiRead.h \
	CommandSiiWrite.h \
	CommandSlaves.h \
	CommandSoeRead.h \
	CommandSoeWrite.h \
	CommandStates.h \
	CommandUpload.h \
	CommandVersion.h \
	CommandXml.h \
	DataTypeHandler.h \
	FoeCommand.h \
	MasterDevice.h \
	NumberListParser.h \
	SdoCommand.h \
	SoeCommand.h \
	sii_crc.h

if ENABLE_EOE
noinst_HEADERS += CommandEoe.h CommandIp.h
else
EXTRA_DIST += CommandEoe.h CommandIp.h
endif

REV = `if test -s $(top_srcdir)/revision; then \
		cat $(top_srcdir)/revision; \
	else \
		git -C $(top_srcdir) describe 2>/dev/null || echo "unknown"; \
	fi`

ethercat_CXXFLAGS = \
	-I$(top_srcdir)/include \
	-I$(top_srcdir)/master \
	-Wall -DREV=$(REV) \
	-fno-strict-aliasing

check_PROGRAMS = foe_read_test
TESTS = $(check_PROGRAMS)

foe_read_test_SOURCES = foe_read_test.cpp CommandFoeRead.cpp FoeCommand.cpp
foe_read_test_CPPFLAGS = \
	-I$(top_srcdir)/include -I$(top_srcdir)/master
foe_read_test_CXXFLAGS = -Wall

#-----------------------------------------------------------------------------
