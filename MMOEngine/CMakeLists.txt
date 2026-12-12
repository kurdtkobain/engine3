# Copyright (C) 2007-2019 SWGEmu
# See file COPYING for copying conditions.

cmake_minimum_required(VERSION 3.20.0 FATAL_ERROR)

project(engine3 CXX C)

# Windows builds are supported with clang-cl (clang in MSVC compatibility mode) and vcpkg.
if(WIN32)
	if (NOT CMAKE_CXX_COMPILER_ID MATCHES "Clang" OR NOT MSVC)
		message(FATAL_ERROR "Windows builds require clang-cl (clang in MSVC compatibility mode).")
	endif()

	set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>DLL")

	# The engine predates modern MSVC headers; keep the Windows headers from defining
	# min/max macros and silence the CRT deprecation warnings for POSIX-style functions.
	add_compile_definitions(NOMINMAX _CRT_SECURE_NO_WARNINGS _WINSOCK_DEPRECATED_NO_WARNINGS)

	# /bigobj is required for the heavily templated translation units,
	# /utf-8 so that source files are read as UTF-8, /Zc:__cplusplus so that
	# __cplusplus reports the real standard instead of 199711L.
	add_compile_options(/bigobj /utf-8 /Zc:__cplusplus)

	# idlc emits hash enums (negative int constants) used as case labels on
	# uint32 switch values; clang treats that narrowing as an error.
	add_compile_options(/clang:-Wno-c++11-narrowing)
endif()

set(CMAKE_CXX_STANDARD 14)
set(CMAKE_CXX_STANDARD_REQUIRED True)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

include(CheckCXXSourceCompiles)
include(CheckCXXCompilerFlag)

option(ENABLE_ASAN "Enables address sanitizer compiling" OFF)
option(ENABLE_TSAN "Enables thread sanitizer compiling" OFF)
option(ENABLE_UBSAN "Enables undefined behavior sanitizer compiling" OFF)
option(ENABLE_NATIVE "Enables -march=native compiler option" ON)
option(ENABLE_ODB_REFERENCES "Enables ODB_REFERENCES define" ON)
option(ENABLE_LOCKFREE_BCLIENT_BUFFERS "Enables lock free base client buffers, requires boost thread" OFF)
option(ENABLE_OMIT_FRAMEPOINTER "Enables -fno-omit-frame-pointer compiler option" ON)
option(USE_MOODYCAMEL_QUEUE "Use the vendored moodycamel queue instead of Boost.Lockfree" OFF)

# Set cmake find moudles path
set(CMAKE_MODULE_PATH ${CMAKE_MODULE_PATH} "${CMAKE_CURRENT_SOURCE_DIR}/build/cmake/Modules/")
MESSAGE(STATUS "CMAKE_MODULE_PATH: " ${CMAKE_MODULE_PATH})

# Add lua includes
include_directories(${CMAKE_CURRENT_SOURCE_DIR}/src)
include_directories(${CMAKE_CURRENT_SOURCE_DIR}/external)

find_package(Lua "5.3" REQUIRED)
include_directories(${LUA_INCLUDE_DIR})

# Find mysql includes
#find_package(MySql REQUIRED)

# Find berkeley includes
if(WIN32)
	# Berkeley DB 5.3 is built from source on Windows (see BerkeleyDB53.cmake)
	include(BerkeleyDB53)
	message(STATUS "Berkeley DB 5.3 will be built from source, headers at ${DB_INCLUDE_DIR}")
else()
	find_package(Berkeley REQUIRED)
endif()
include_directories(${DB_INCLUDE_DIR})

find_package(OpenSSL REQUIRED)
include_directories(${OPENSSL_INCLUDE_DIR})

find_package(ZLIB REQUIRED)
include_directories(${ZLIB_INCLUDE_DIRS})

find_package(Java 1.5 COMPONENTS Runtime REQUIRED)

if(WIN32)
	# PThreads4W provides the pthreads API on Windows (vcpkg port: pthreads)
	find_package(PThreads4W CONFIG REQUIRED)
	set(PTHREAD_LIB_LINK PThreads4W::PThreads4W_CXXEXC)
else()
	set(CMAKE_THREAD_PREFER_PTHREAD TRUE)
	set(THREADS_PREFER_PTHREAD_FLAG TRUE)
	find_package(Threads REQUIRED)
	set(PTHREAD_LIB_LINK Threads::Threads)
endif()

find_program(CCACHE_FOUND ccache)

if(CCACHE_FOUND)
	set_property(GLOBAL PROPERTY RULE_LAUNCH_COMPILE ccache)
	set_property(GLOBAL PROPERTY RULE_LAUNCH_LINK ccache)
endif(CCACHE_FOUND)

set(Boost_USE_STATIC_LIBS OFF)
set(Boost_USE_MULTITHREADED ON)
set(Boost_USE_STATIC_RUNTIME OFF)

if (ENABLE_ODB_REFERENCES)
	add_definitions(-DODB_REFERENCES)
endif()

if (USE_MOODYCAMEL_QUEUE)
	message(STATUS "Using moodycamel concurrent queue")
	add_definitions(-DE3_USE_MOODYCAMEL_QUEUE)
else()
	find_package(Boost REQUIRED)

	if(Boost_FOUND)
		include_directories(${Boost_INCLUDE_DIRS})
	endif()
endif()

if (ENABLE_LOCKFREE_BCLIENT_BUFFERS)
	add_definitions(-DLOCKFREE_BCLIENT_BUFFERS)
endif()

function(check_working_cxx_atomics varname)
	set(OLD_CMAKE_REQUIRED_FLAGS ${CMAKE_REQUIRED_FLAGS})
	set(CMAKE_REQUIRED_FLAGS "-std=c++11")
	CHECK_CXX_SOURCE_COMPILES("
	#include <atomic>
	struct test_type { float x[3]; };
	std::atomic<test_type> atom;
	test_type old;
	test_type newval;
	int main() {
	newval.x[2] = 3;
	return atom.compare_exchange_strong(old, newval);
	}
	" ${varname})
	set(CMAKE_REQUIRED_FLAGS ${OLD_CMAKE_REQUIRED_FLAGS})
endfunction(check_working_cxx_atomics)

check_working_cxx_atomics(HAVE_CXX_ATOMICS_WITHOUT_LIB)

if (NOT HAVE_CXX_ATOMICS_WITHOUT_LIB AND NOT WIN32)
	find_package(GccAtomic REQUIRED)
endif()

add_definitions(-DDEFAULT_DYNAMIC_CAST)

if (NOT MSVC AND (CMAKE_CXX_COMPILER_ID MATCHES "Clang" OR CMAKE_CXX_COMPILER_ID STREQUAL "GNU"))
    # Define global build gcc compatible flags to check and add if available
    set(GCCEXTRAFLAGS -Wall
	-Wextra
	-Wno-unused
	-Wno-sign-compare
	-Wno-multichar
	-Wno-unused-parameter
	-Wno-overloaded-virtual
	-Wno-missing-declarations
	-Wno-return-std-move
	-Wno-implicit-fallthrough
	-Wno-class-memaccess
	-fcolor-diagnostics
	-Wno-deprecated-copy)

    foreach(flag_comp ${GCCEXTRAFLAGS})
	CHECK_CXX_COMPILER_FLAG(${flag_comp} CxxFlag${flag_comp})

	if (CxxFlag${flag_comp})
		set (CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} ${flag_comp}")
	endif()
    endforeach(flag_comp)

    if (ENABLE_ASAN)
	   set (CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -fsanitize=address")
	   set (CMAKE_EXE_LINKER_FLAGS "${CMAKE_STATIC_LINKER_FLAGS} -fsanitize=address")

	   message(STATUS "Adress sanitizer enabled")
    endif(ENABLE_ASAN)

    if (ENABLE_TSAN)
	   set (CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -fsanitize=thread")
	   set (CMAKE_EXE_LINKER_FLAGS "${CMAKE_STATIC_LINKER_FLAGS} -fsanitize=thread")

	   message(STATUS "Thread sanitizer enabled")
    endif(ENABLE_TSAN)

    if (ENABLE_UBSAN)
	   set (CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -fsanitize=undefined")
	   set (CMAKE_EXE_LINKER_FLAGS "${CMAKE_STATIC_LINKER_FLAGS} -fsanitize=undefined")

	   message(STATUS "Undefined behavior sanitizer sanitizer enabled")
    endif(ENABLE_UBSAN)

    if (ENABLE_NATIVE)
	   CHECK_CXX_COMPILER_FLAG(-march=native CxxFlagMnative)

	   if (CxxFlagMnative)
	        set (CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -march=native")
	   endif (CxxFlagMnative)
    endif(ENABLE_NATIVE)

    if (ENABLE_OMIT_FRAMEPOINTER)
	   CHECK_CXX_COMPILER_FLAG(-fno-omit-frame-pointer CxxFlagFramePointer)

	   if (CxxFlagFramePointer)
           	set (CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -fno-omit-frame-pointer")
	   endif (CxxFlagFramePointer)
    endif()
endif()



# Define build flags for public or private engine builds
if (ENGINE_TYPE EQUAL 2)
	message(STATUS "Building public engine")

	add_definitions(-DVERSION_PUBLIC)
else ()
	message(STATUS "Building private engine")
endif ()

if(WIN32)
	set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/lib/win32")
	set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/lib/win32")
else()
	set(CMAKE_LIBRARY_OUTPUT_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/lib/unix")
	set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/lib/unix")
endif()

add_subdirectory(src)

option(BUILD_TESTSUITE3 "Build the engine3 test suite" ON)
if(BUILD_TESTSUITE3 AND NOT WIN32)
	add_subdirectory(src/testsuite3)
endif()

set_source_files_properties(tags PROPERTIES GENERATED true)
add_custom_target(engine3tags
    COMMAND ctags -R --fields=+iaS --extra=+q src/
    WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR})

set_source_files_properties(compile_commands.json PROPERTIES GENERATED true)
add_custom_target(engine3compdb
	COMMAND compdb -p ${CMAKE_BINARY_DIR} list > compile_commands.json
	WORKING_DIRECTORY ${CMAKE_CURRENT_SOURCE_DIR})

add_dependencies(engine3compdb engine3)

