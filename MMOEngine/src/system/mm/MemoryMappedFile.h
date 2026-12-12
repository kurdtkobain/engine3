/*
** Copyright (C) 2007-2019 SWGEmu
** See file COPYING for copying conditions.
*/

#ifndef MEMORYMAPPEDFILE_H_
#define MEMORYMAPPEDFILE_H_

#include "Heap.h"

#ifndef PLATFORM_WIN

namespace sys {
  namespace mm {

	class MemoryMappedFile : public Heap {
		const char* fileName;
		uint32 fileSize;

		int deviceFD;

	public:
		MemoryMappedFile(const char* name, uint32 size);

		void create() {
			Heap::create(fileSize);
		}

	protected:
		void openDevice();
	};

} // namespace mm
} // namespace sys

#endif // PLATFORM_WIN

using namespace sys::mm;

#endif /* MEMORYMAPPEDFILE_H_ */
