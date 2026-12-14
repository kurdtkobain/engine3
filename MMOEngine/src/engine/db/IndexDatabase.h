/**
 * @author      : theanswer (theanswer@hyperv)
 * @file        : IndexDatabase
 * @created     : Saturday Aug 03, 2019 08:09:20 UTC
 */

#ifndef INDEXDATABASE_H

#define INDEXDATABASE_H

#include "system/lang.h"

#include "engine/log/Logger.h"

#include "DatabaseFacade.h"

#include "ObjectDatabase.h"

namespace engine {
  namespace db {

	class DatabaseManager;

	class IndexDatabase : public ObjectDatabase {
	protected:
		IndexDatabase();

	public:
		IndexDatabase(DatabaseManager* dbEnv, const String& dbFileName, bool compression);

	 	bool isIndexDatabase() const {
			return true;
		}

	};

	class IndexDatabaseIterator : public LocalDatabaseIterator {
	public:
		IndexDatabaseIterator(engine::db::Transaction* transaction, LocalDatabase* database)
			: LocalDatabaseIterator(transaction, database) {
		}

		IndexDatabaseIterator(IndexDatabase* database, const engine::db::CursorConfig& config = engine::db::CursorConfig::DEFAULT, bool useCurrentThreadTransaction = false)
			: LocalDatabaseIterator(database, config, useCurrentThreadTransaction) {
		}

		IndexDatabaseIterator(engine::db::ObjectStoreDatabase* databaseHandle)
			: LocalDatabaseIterator(databaseHandle) {
		}

		bool setKeyAndGetValue(uint64 key, uint64& primaryKey, ObjectInputStream* data,
				uint32 lockMode = engine::db::LockMode::READ_UNCOMMITED, bool compressed = false);

		bool getNextKeyAndValue(uint64 key, uint64& primaryKey, ObjectInputStream* data,
				uint32 lockMode = engine::db::LockMode::READ_UNCOMMITED, bool compressed = false);
	};

  }
}

#endif /* end of include guard INDEXDATABASE_H */

