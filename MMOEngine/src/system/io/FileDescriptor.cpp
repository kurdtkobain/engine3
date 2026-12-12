/*
** Copyright (C) 2007-2019 SWGEmu
** See file COPYING for copying conditions.
*/

#include "system/platform.h"

#ifndef PLATFORM_WIN
#include <sys/ioctl.h>
#endif

#include "system/lang/StringBuffer.h"

#include "system/io/IOException.h"

#include "FileDescriptor.h"

void FileDescriptor::setBlocking(bool b) {
	#ifndef PLATFORM_WIN
		unsigned long mode = !b;

		int ret = ioctl(fileDescriptor, FIONBIO, &mode );
		if (ret < 0)
			throw IOException("unable to set blocking mode");
	#else
		u_long mode = b ? 0 : 1;

		if (ioctlsocket((SOCKET) fileDescriptor, FIONBIO, &mode) != 0) {
			// Pipes and files are not sockets; leave them in their default mode.
			if (WSAGetLastError() != WSAENOTSOCK)
				throw IOException("unable to set blocking mode");
		}
	#endif
}
