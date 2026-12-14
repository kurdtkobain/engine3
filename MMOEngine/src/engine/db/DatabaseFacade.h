#ifndef DATABASEFACADE_H_
#define DATABASEFACADE_H_

#include "system/platform.h"

#include "berkeley/BerkeleyDatabase.h"
#include "berkeley/Environment.h"
#include "berkeley/EnvironmentConfig.h"
#include "berkeley/TransactionConfig.h"
#include "berkeley/CheckpointConfig.h"

/*
 * Backend-neutral entry point for the object persistence layer.
 *
 * Everything outside engine/db/berkeley should include this header instead of
 * a backend header and use these names. Berkeley DB is currently the only
 * backend; the SQL backends planned in DB_FACADE_PLAN.md will provide the same
 * types behind this facade.
 */
namespace engine {
  namespace db {

	enum class DatabaseBackend {
		BERKELEY_DB
		// SQLITE,  // planned
		// MYSQL    // planned
	};

	using ObjectStoreDatabase = berkeley::BerkeleyDatabase;
	using Environment = berkeley::Environment;
	using EnvironmentConfig = berkeley::EnvironmentConfig;
	using Transaction = berkeley::Transaction;
	using TransactionConfig = berkeley::TransactionConfig;
	using Cursor = berkeley::Cursor;
	using CursorConfig = berkeley::CursorConfig;
	using DatabaseConfig = berkeley::DatabaseConfig;
	using DatabaseEntry = berkeley::DatabaseEntry;
	using DatabaseFileType = berkeley::DatabaseType;
	using CheckpointConfig = berkeley::CheckpointConfig;
	using LockMode = berkeley::LockMode;

	inline DatabaseBackend getConfiguredBackend() {
		return DatabaseBackend::BERKELEY_DB;
	}

  } // namespace db
} // namespace engine

#endif /* DATABASEFACADE_H_ */
