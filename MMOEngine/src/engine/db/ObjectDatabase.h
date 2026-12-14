/*
** Copyright (C) 2007-2019 SWGEmu
** See file COPYING for copying conditions.
*/
#ifndef ENGINE_DB_OBJECTDATABASE_H_
#define ENGINE_DB_OBJECTDATABASE_H_

#include "system/lang.h"

#include "engine/log/Logger.h"

#include "DatabaseFacade.h"

#include "LocalDatabase.h"

namespace engine {
  namespace db {

	class DatabaseManager;

	class ObjectDatabase : public LocalDatabase {
	protected:
		ObjectDatabase() {
			dbType = LocalDatabase::OBJECTDATABASE;
		}

	public:
		ObjectDatabase(DatabaseManager* dbEnv, const String& dbFileName, bool compression, DatabaseType databaseType = LocalDatabase::OBJECTDATABASE);

		int getData(uint64 objKey, ObjectInputStream* objectData, uint32 lockMode = engine::db::LockMode::READ_UNCOMMITED, bool compressed = false, bool readThreadLocalTransaction = false);
		int getDataNoTx(uint64 objKey, ObjectInputStream* objectData, uint32 lockMode = engine::db::LockMode::READ_UNCOMMITED, bool compressed = false);

		//stream will be deleted
		int putData(uint64 objKey, Stream* stream, Object* object, engine::db::Transaction* masterTransaction = nullptr);
		int deleteData(uint64 objKey, engine::db::Transaction* masterTransaction = nullptr);

		int tryPutData(uint64 objKey, Stream* stream, engine::db::Transaction* transaction);
		int tryDeleteData(uint64 objKey, engine::db::Transaction* transaction);

		bool isObjectDatabase() const {
			return true;
		}

	};

	class ObjectDatabaseIterator : public LocalDatabaseIterator {
	public:
		ObjectDatabaseIterator(engine::db::Transaction* transaction, LocalDatabase* database)
			: LocalDatabaseIterator(transaction, database) {

		}

		ObjectDatabaseIterator(ObjectDatabase* database, const engine::db::CursorConfig& config = engine::db::CursorConfig::DEFAULT, bool useCurrentThreadTransaction = false)
			: LocalDatabaseIterator(database, config, useCurrentThreadTransaction) {
		}

		ObjectDatabaseIterator(engine::db::ObjectStoreDatabase* databaseHandle) :
			LocalDatabaseIterator(databaseHandle) {

		}

		bool getNextKeyAndValue(uint64& key, ObjectInputStream* data, uint32 lockMode = engine::db::LockMode::READ_UNCOMMITED, bool compressed = false);

		//returns raw compressed data
		int getNextKeyAndValueMultiple(engine::db::DatabaseEntry& data, uint32 lockMode = engine::db::LockMode::READ_UNCOMMITED);

		bool getNextKey(uint64& key, uint32 lockMode = engine::db::LockMode::READ_UNCOMMITED);

		bool getSearchKey(uint64 key, ObjectInputStream* data, uint32 lockMode = engine::db::LockMode::READ_UNCOMMITED);
		bool getSearchKeyRange(uint64& key, ObjectInputStream* data, uint32 lockMode = engine::db::LockMode::READ_UNCOMMITED);

		bool getLastKey(uint64& key, uint32 lockMode = engine::db::LockMode::READ_UNCOMMITED);
		bool getPrevKey(uint64& key, uint32 lockMode = engine::db::LockMode::READ_UNCOMMITED);
		bool getPrevKeyAndValue(uint64& key, ObjectInputStream* data, uint32 lockMode = engine::db::LockMode::READ_UNCOMMITED);

	};

  } // namespace db
} // namespace engine

#endif /* ENGINE_DB_OBJECTDATABASE_H_ */
