# Builds Berkeley DB 5.3.28 from the official Oracle archive on Windows.
#
# Oracle does not provide a CMake build, so this module downloads the source
# at configure time and compiles the same source set as the shipped Visual
# Studio project (build_windows/VS10/db.vcxproj).
#
# Defines the target berkeleydb53 and sets DB_INCLUDE_DIR / DB_LIBRARIES.

if (NOT WIN32)
	return()
endif()

if (NOT TARGET berkeleydb53)
	include(FetchContent)

	if (CMAKE_VERSION VERSION_GREATER_EQUAL 3.24)
		set(BDB_DOWNLOAD_OPTIONS DOWNLOAD_EXTRACT_TIMESTAMP TRUE)
	endif()

	FetchContent_Declare(berkeleydb53
		URL https://download.oracle.com/berkeley-db/db-5.3.28.NC.zip
		${BDB_DOWNLOAD_OPTIONS})
	FetchContent_MakeAvailable(berkeleydb53)

	set(BDB_ROOT "${berkeleydb53_SOURCE_DIR}" CACHE INTERNAL "Berkeley DB 5.3 source tree" FORCE)
	if (EXISTS "${berkeleydb53_SOURCE_DIR}/db-5.3.28.NC")
		set(BDB_ROOT "${berkeleydb53_SOURCE_DIR}/db-5.3.28.NC" CACHE INTERNAL "Berkeley DB 5.3 source tree" FORCE)
	endif()

	set(BDB_SOURCES
	"${BDB_ROOT}/src/btree/bt_compact.c"
	"${BDB_ROOT}/src/btree/bt_compare.c"
	"${BDB_ROOT}/src/btree/bt_compress.c"
	"${BDB_ROOT}/src/btree/bt_conv.c"
	"${BDB_ROOT}/src/btree/bt_curadj.c"
	"${BDB_ROOT}/src/btree/bt_cursor.c"
	"${BDB_ROOT}/src/btree/bt_delete.c"
	"${BDB_ROOT}/src/btree/bt_method.c"
	"${BDB_ROOT}/src/btree/bt_open.c"
	"${BDB_ROOT}/src/btree/bt_put.c"
	"${BDB_ROOT}/src/btree/bt_rec.c"
	"${BDB_ROOT}/src/btree/bt_reclaim.c"
	"${BDB_ROOT}/src/btree/bt_recno.c"
	"${BDB_ROOT}/src/btree/bt_rsearch.c"
	"${BDB_ROOT}/src/btree/bt_search.c"
	"${BDB_ROOT}/src/btree/bt_split.c"
	"${BDB_ROOT}/src/btree/bt_stat.c"
	"${BDB_ROOT}/src/btree/bt_upgrade.c"
	"${BDB_ROOT}/src/btree/bt_verify.c"
	"${BDB_ROOT}/src/btree/btree_auto.c"
	"${BDB_ROOT}/src/db/crdel_auto.c"
	"${BDB_ROOT}/src/db/crdel_rec.c"
	"${BDB_ROOT}/src/common/crypto_stub.c"
	"${BDB_ROOT}/lang/cxx/cxx_channel.cpp"
	"${BDB_ROOT}/lang/cxx/cxx_db.cpp"
	"${BDB_ROOT}/lang/cxx/cxx_dbc.cpp"
	"${BDB_ROOT}/lang/cxx/cxx_dbt.cpp"
	"${BDB_ROOT}/lang/cxx/cxx_env.cpp"
	"${BDB_ROOT}/lang/cxx/cxx_except.cpp"
	"${BDB_ROOT}/lang/cxx/cxx_lock.cpp"
	"${BDB_ROOT}/lang/cxx/cxx_logc.cpp"
	"${BDB_ROOT}/lang/cxx/cxx_mpool.cpp"
	"${BDB_ROOT}/lang/cxx/cxx_multi.cpp"
	"${BDB_ROOT}/lang/cxx/cxx_seq.cpp"
	"${BDB_ROOT}/lang/cxx/cxx_site.cpp"
	"${BDB_ROOT}/lang/cxx/cxx_txn.cpp"
	"${BDB_ROOT}/src/db/db.c"
	"${BDB_ROOT}/src/db/db_am.c"
	"${BDB_ROOT}/src/db/db_auto.c"
	"${BDB_ROOT}/src/common/clock.c"
	"${BDB_ROOT}/src/db/db_backup.c"
	"${BDB_ROOT}/src/common/db_byteorder.c"
	"${BDB_ROOT}/src/db/db_cam.c"
	"${BDB_ROOT}/src/db/db_cds.c"
	"${BDB_ROOT}/src/db/db_compact.c"
	"${BDB_ROOT}/src/db/db_conv.c"
	"${BDB_ROOT}/src/db/db_copy.c"
	"${BDB_ROOT}/src/db/db_dispatch.c"
	"${BDB_ROOT}/src/db/db_dup.c"
	"${BDB_ROOT}/src/common/db_err.c"
	"${BDB_ROOT}/src/common/db_getlong.c"
	"${BDB_ROOT}/src/common/db_idspace.c"
	"${BDB_ROOT}/src/common/db_compint.c"
	"${BDB_ROOT}/src/db/db_iface.c"
	"${BDB_ROOT}/src/db/db_join.c"
	"${BDB_ROOT}/src/common/db_log2.c"
	"${BDB_ROOT}/src/db/db_meta.c"
	"${BDB_ROOT}/src/db/db_method.c"
	"${BDB_ROOT}/src/db/db_open.c"
	"${BDB_ROOT}/src/db/db_overflow.c"
	"${BDB_ROOT}/src/db/db_ovfl_vrfy.c"
	"${BDB_ROOT}/src/db/db_pr.c"
	"${BDB_ROOT}/src/db/db_rec.c"
	"${BDB_ROOT}/src/db/db_reclaim.c"
	"${BDB_ROOT}/src/db/db_remove.c"
	"${BDB_ROOT}/src/db/db_rename.c"
	"${BDB_ROOT}/src/db/db_ret.c"
	"${BDB_ROOT}/src/db/db_setid.c"
	"${BDB_ROOT}/src/db/db_setlsn.c"
	"${BDB_ROOT}/src/common/db_shash.c"
	"${BDB_ROOT}/src/db/db_sort_multiple.c"
	"${BDB_ROOT}/src/db/db_stati.c"
	"${BDB_ROOT}/src/db/db_truncate.c"
	"${BDB_ROOT}/src/db/db_upg.c"
	"${BDB_ROOT}/src/db/db_upg_opd.c"
	"${BDB_ROOT}/src/db/db_vrfy.c"
	"${BDB_ROOT}/src/db/db_vrfyutil.c"
	"${BDB_ROOT}/src/db/partition.c"
	"${BDB_ROOT}/lang/dbm/dbm.c"
	"${BDB_ROOT}/src/dbreg/dbreg.c"
	"${BDB_ROOT}/src/dbreg/dbreg_auto.c"
	"${BDB_ROOT}/src/dbreg/dbreg_rec.c"
	"${BDB_ROOT}/src/dbreg/dbreg_stat.c"
	"${BDB_ROOT}/src/dbreg/dbreg_util.c"
	"${BDB_ROOT}/src/common/dbt.c"
	"${BDB_ROOT}/src/env/env_alloc.c"
	"${BDB_ROOT}/src/env/env_backup.c"
	"${BDB_ROOT}/src/env/env_config.c"
	"${BDB_ROOT}/src/env/env_failchk.c"
	"${BDB_ROOT}/src/env/env_file.c"
	"${BDB_ROOT}/src/env/env_globals.c"
	"${BDB_ROOT}/src/env/env_method.c"
	"${BDB_ROOT}/src/env/env_name.c"
	"${BDB_ROOT}/src/env/env_open.c"
	"${BDB_ROOT}/src/env/env_recover.c"
	"${BDB_ROOT}/src/env/env_region.c"
	"${BDB_ROOT}/src/env/env_register.c"
	"${BDB_ROOT}/src/env/env_sig.c"
	"${BDB_ROOT}/src/env/env_stat.c"
	"${BDB_ROOT}/src/fileops/fileops_auto.c"
	"${BDB_ROOT}/src/fileops/fop_basic.c"
	"${BDB_ROOT}/src/fileops/fop_rec.c"
	"${BDB_ROOT}/src/fileops/fop_util.c"
	"${BDB_ROOT}/src/hash/hash.c"
	"${BDB_ROOT}/src/hash/hash_auto.c"
	"${BDB_ROOT}/src/hash/hash_compact.c"
	"${BDB_ROOT}/src/hash/hash_conv.c"
	"${BDB_ROOT}/src/hash/hash_dup.c"
	"${BDB_ROOT}/src/hash/hash_func.c"
	"${BDB_ROOT}/src/hash/hash_meta.c"
	"${BDB_ROOT}/src/hash/hash_method.c"
	"${BDB_ROOT}/src/hash/hash_open.c"
	"${BDB_ROOT}/src/hash/hash_page.c"
	"${BDB_ROOT}/src/hash/hash_rec.c"
	"${BDB_ROOT}/src/hash/hash_reclaim.c"
	"${BDB_ROOT}/src/hash/hash_stat.c"
	"${BDB_ROOT}/src/hash/hash_upgrade.c"
	"${BDB_ROOT}/src/hash/hash_verify.c"
	"${BDB_ROOT}/src/heap/heap.c"
	"${BDB_ROOT}/src/heap/heap_auto.c"
	"${BDB_ROOT}/src/heap/heap_autop.c"
	"${BDB_ROOT}/src/heap/heap_backup.c"
	"${BDB_ROOT}/src/heap/heap_conv.c"
	"${BDB_ROOT}/src/heap/heap_method.c"
	"${BDB_ROOT}/src/heap/heap_open.c"
	"${BDB_ROOT}/src/heap/heap_rec.c"
	"${BDB_ROOT}/src/heap/heap_reclaim.c"
	"${BDB_ROOT}/src/heap/heap_stat.c"
	"${BDB_ROOT}/src/heap/heap_verify.c"
	"${BDB_ROOT}/src/hmac/hmac.c"
	"${BDB_ROOT}/lang/hsearch/hsearch.c"
	"${BDB_ROOT}/src/clib/isalpha.c"
	"${BDB_ROOT}/src/lock/lock.c"
	"${BDB_ROOT}/src/lock/lock_deadlock.c"
	"${BDB_ROOT}/src/lock/lock_failchk.c"
	"${BDB_ROOT}/src/lock/lock_id.c"
	"${BDB_ROOT}/src/lock/lock_list.c"
	"${BDB_ROOT}/src/lock/lock_method.c"
	"${BDB_ROOT}/src/lock/lock_region.c"
	"${BDB_ROOT}/src/lock/lock_stat.c"
	"${BDB_ROOT}/src/lock/lock_timer.c"
	"${BDB_ROOT}/src/lock/lock_util.c"
	"${BDB_ROOT}/src/log/log.c"
	"${BDB_ROOT}/src/log/log_archive.c"
	"${BDB_ROOT}/src/log/log_compare.c"
	"${BDB_ROOT}/src/log/log_debug.c"
	"${BDB_ROOT}/src/log/log_get.c"
	"${BDB_ROOT}/src/log/log_method.c"
	"${BDB_ROOT}/src/log/log_print.c"
	"${BDB_ROOT}/src/log/log_put.c"
	"${BDB_ROOT}/src/log/log_stat.c"
	"${BDB_ROOT}/src/log/log_verify.c"
	"${BDB_ROOT}/src/log/log_verify_util.c"
	"${BDB_ROOT}/src/log/log_verify_auto.c"
	"${BDB_ROOT}/src/log/log_verify_int.c"
	"${BDB_ROOT}/src/common/mkpath.c"
	"${BDB_ROOT}/src/mp/mp_alloc.c"
	"${BDB_ROOT}/src/mp/mp_backup.c"
	"${BDB_ROOT}/src/mp/mp_bh.c"
	"${BDB_ROOT}/src/mp/mp_fget.c"
	"${BDB_ROOT}/src/mp/mp_fmethod.c"
	"${BDB_ROOT}/src/mp/mp_fopen.c"
	"${BDB_ROOT}/src/mp/mp_fput.c"
	"${BDB_ROOT}/src/mp/mp_fset.c"
	"${BDB_ROOT}/src/mp/mp_method.c"
	"${BDB_ROOT}/src/mp/mp_mvcc.c"
	"${BDB_ROOT}/src/mp/mp_region.c"
	"${BDB_ROOT}/src/mp/mp_register.c"
	"${BDB_ROOT}/src/mp/mp_resize.c"
	"${BDB_ROOT}/src/mp/mp_stat.c"
	"${BDB_ROOT}/src/mp/mp_sync.c"
	"${BDB_ROOT}/src/mp/mp_trickle.c"
	"${BDB_ROOT}/src/mutex/mut_alloc.c"
	"${BDB_ROOT}/src/mutex/mut_failchk.c"
	"${BDB_ROOT}/src/mutex/mut_method.c"
	"${BDB_ROOT}/src/mutex/mut_region.c"
	"${BDB_ROOT}/src/mutex/mut_stat.c"
	"${BDB_ROOT}/src/mutex/mut_win32.c"
	"${BDB_ROOT}/src/common/openflags.c"
	"${BDB_ROOT}/src/os/os_abort.c"
	"${BDB_ROOT}/src/os/os_addrinfo.c"
	"${BDB_ROOT}/src/os_windows/os_abs.c"
	"${BDB_ROOT}/src/os/os_alloc.c"
	"${BDB_ROOT}/src/os_windows/os_clock.c"
	"${BDB_ROOT}/src/os_windows/os_config.c"
	"${BDB_ROOT}/src/os_windows/os_cpu.c"
	"${BDB_ROOT}/src/os/os_ctime.c"
	"${BDB_ROOT}/src/os_windows/os_dir.c"
	"${BDB_ROOT}/src/os_windows/os_errno.c"
	"${BDB_ROOT}/src/os_windows/os_fid.c"
	"${BDB_ROOT}/src/os_windows/os_flock.c"
	"${BDB_ROOT}/src/os_windows/os_fsync.c"
	"${BDB_ROOT}/src/os_windows/os_getenv.c"
	"${BDB_ROOT}/src/os_windows/os_handle.c"
	"${BDB_ROOT}/src/os_windows/os_map.c"
	"${BDB_ROOT}/src/os_windows/os_mkdir.c"
	"${BDB_ROOT}/src/os_windows/os_open.c"
	"${BDB_ROOT}/src/os/os_path.c"
	"${BDB_ROOT}/src/os/os_pid.c"
	"${BDB_ROOT}/src/os_windows/os_rename.c"
	"${BDB_ROOT}/src/os/os_root.c"
	"${BDB_ROOT}/src/os/os_rpath.c"
	"${BDB_ROOT}/src/os_windows/os_rw.c"
	"${BDB_ROOT}/src/os_windows/os_seek.c"
	"${BDB_ROOT}/src/os/os_stack.c"
	"${BDB_ROOT}/src/os_windows/os_stat.c"
	"${BDB_ROOT}/src/os/os_tmpdir.c"
	"${BDB_ROOT}/src/os_windows/os_truncate.c"
	"${BDB_ROOT}/src/os/os_uid.c"
	"${BDB_ROOT}/src/os_windows/os_unlink.c"
	"${BDB_ROOT}/src/os_windows/os_yield.c"
	"${BDB_ROOT}/src/qam/qam.c"
	"${BDB_ROOT}/src/qam/qam_auto.c"
	"${BDB_ROOT}/src/qam/qam_conv.c"
	"${BDB_ROOT}/src/qam/qam_files.c"
	"${BDB_ROOT}/src/qam/qam_method.c"
	"${BDB_ROOT}/src/qam/qam_open.c"
	"${BDB_ROOT}/src/qam/qam_rec.c"
	"${BDB_ROOT}/src/qam/qam_stat.c"
	"${BDB_ROOT}/src/qam/qam_upgrade.c"
	"${BDB_ROOT}/src/qam/qam_verify.c"
	"${BDB_ROOT}/src/rep/rep_automsg.c"
	"${BDB_ROOT}/src/rep/rep_backup.c"
	"${BDB_ROOT}/src/rep/rep_elect.c"
	"${BDB_ROOT}/src/rep/rep_lease.c"
	"${BDB_ROOT}/src/rep/rep_log.c"
	"${BDB_ROOT}/src/rep/rep_method.c"
	"${BDB_ROOT}/src/rep/rep_record.c"
	"${BDB_ROOT}/src/rep/rep_region.c"
	"${BDB_ROOT}/src/rep/rep_stat.c"
	"${BDB_ROOT}/src/rep/rep_util.c"
	"${BDB_ROOT}/src/rep/rep_verify.c"
	"${BDB_ROOT}/src/repmgr/repmgr_auto.c"
	"${BDB_ROOT}/src/repmgr/repmgr_automsg.c"
	"${BDB_ROOT}/src/repmgr/repmgr_elect.c"
	"${BDB_ROOT}/src/repmgr/repmgr_method.c"
	"${BDB_ROOT}/src/repmgr/repmgr_msg.c"
	"${BDB_ROOT}/src/repmgr/repmgr_net.c"
	"${BDB_ROOT}/src/repmgr/repmgr_queue.c"
	"${BDB_ROOT}/src/repmgr/repmgr_rec.c"
	"${BDB_ROOT}/src/repmgr/repmgr_sel.c"
	"${BDB_ROOT}/src/repmgr/repmgr_stat.c"
	"${BDB_ROOT}/src/repmgr/repmgr_util.c"
	"${BDB_ROOT}/src/repmgr/repmgr_windows.c"
	"${BDB_ROOT}/src/sequence/seq_stat.c"
	"${BDB_ROOT}/src/sequence/sequence.c"
	"${BDB_ROOT}/src/hmac/sha1.c"
	"${BDB_ROOT}/src/clib/strsep.c"
	"${BDB_ROOT}/src/txn/txn.c"
	"${BDB_ROOT}/src/txn/txn_auto.c"
	"${BDB_ROOT}/src/txn/txn_chkpt.c"
	"${BDB_ROOT}/src/txn/txn_failchk.c"
	"${BDB_ROOT}/src/txn/txn_method.c"
	"${BDB_ROOT}/src/txn/txn_rec.c"
	"${BDB_ROOT}/src/txn/txn_recover.c"
	"${BDB_ROOT}/src/txn/txn_region.c"
	"${BDB_ROOT}/src/txn/txn_stat.c"
	"${BDB_ROOT}/src/txn/txn_util.c"
	"${BDB_ROOT}/src/common/os_method.c"
	"${BDB_ROOT}/src/common/util_cache.c"
	"${BDB_ROOT}/src/common/util_log.c"
	"${BDB_ROOT}/src/common/util_sig.c"
	"${BDB_ROOT}/src/common/zerofill.c"
	"${BDB_ROOT}/src/xa/xa.c"
	"${BDB_ROOT}/src/xa/xa_map.c"
	)

	add_library(berkeleydb53 STATIC ${BDB_SOURCES})

	target_include_directories(berkeleydb53 PUBLIC "${BDB_ROOT}/build_windows")
	target_include_directories(berkeleydb53 PRIVATE "${BDB_ROOT}/src" "${BDB_ROOT}/src/dbinc" "${BDB_ROOT}/include")

	target_compile_definitions(berkeleydb53 PRIVATE
		_UNICODE UNICODE
		_CRT_SECURE_NO_DEPRECATE _CRT_NONSTDC_NO_DEPRECATE
		NDEBUG)

	set_target_properties(berkeleydb53 PROPERTIES
		CXX_STANDARD 14
		CXX_STANDARD_REQUIRED TRUE)

	# The historic DBM/hsearch compatibility macros in db.h (#define store(a, b),
	# fetch(a), ...) collide with C++ standard library member names such as
	# std::atomic::store when db.h is included before <atomic>. The library
	# itself never uses them, so keep them out of C++ translation units.
	set(BDB_DB_H "${BDB_ROOT}/build_windows/db.h")
	file(READ "${BDB_DB_H}" BDB_DB_H_CONTENT)
	if (NOT BDB_DB_H_CONTENT MATCHES "E3_UNDEF_LEGACY_DBM_MACROS")
		file(APPEND "${BDB_DB_H}" "\n/* E3_UNDEF_LEGACY_DBM_MACROS */\n#if defined(__cplusplus)\n#undef delete\n#undef fetch\n#undef firstkey\n#undef nextkey\n#undef store\n#undef dbminit\n#undef dbmclose\n#undef hcreate\n#undef hsearch\n#undef hdestroy\n#endif\n")
	endif()

	# Likewise, the internal atomic helpers use the names of C++ <atomic>
	# free functions (atomic_init, atomic_read, ...).
	set(BDB_ATOMIC_H "${BDB_ROOT}/src/dbinc/atomic.h")
	file(READ "${BDB_ATOMIC_H}" BDB_ATOMIC_H_CONTENT)
	if (NOT BDB_ATOMIC_H_CONTENT MATCHES "E3_UNDEF_ATOMIC_MACROS")
		file(APPEND "${BDB_ATOMIC_H}" "\n/* E3_UNDEF_ATOMIC_MACROS */\n#if defined(__cplusplus)\n#undef atomic_read\n#undef atomic_init\n#undef atomic_inc\n#undef atomic_dec\n#undef atomic_compare_exchange\n#endif\n")
	endif()

	if (MSVC)
		target_compile_options(berkeleydb53 PRIVATE /W0)
	endif()
endif()

set(DB_INCLUDE_DIR "${BDB_ROOT}/build_windows")
set(DB_LIBRARIES berkeleydb53)
