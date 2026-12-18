//
//  MKLoRaSwiftSyncDatabaseManager.swift
//  MKLoRaSwiftCommonModule
//
//  Created by aa on 2026/12/18.
//

import Foundation

import MKBaseSwiftModule

/// 同步数据数据库管理
public class MKLoRaSwiftSyncDatabaseManager {

    /// 初始化数据库
    public class func initDataBase(databaseName: String, tableName: String) -> Bool {
        guard let db = MKLoRaSwiftSQLiteDatabase(path: MKPath.filePath(databaseName)) else {
            return false
        }
        let sqlCreateTable = "create table if not exists \(tableName) (date text,rawData text,record text)"
        guard db.execute(sqlCreateTable) else {
            db.close()
            return false
        }
        ensureRecordColumn(tableName: tableName, db: db)
        db.close()
        return true
    }

    /// 插入同步数据
    public class func insertDataList(_ dataList: [[String: Any]]?,
                                     databaseName: String,
                                     tableName: String,
                                     sucBlock: (() -> Void)?,
                                     failedBlock: ((NSError) -> Void)?) {
        guard let dataList = dataList else {
            operationFailedBlock(failedBlock, msg: "insert data error")
            return
        }
        let dbPath = MKPath.filePath(databaseName)
        guard let db = MKLoRaSwiftSQLiteDatabase(path: dbPath) else {
            operationFailedBlock(failedBlock, msg: "insert data error")
            return
        }
        let sqlCreateTable = "create table if not exists \(tableName) (date text,rawData text,record text)"
        guard db.execute(sqlCreateTable) else {
            db.close()
            operationFailedBlock(failedBlock, msg: "insert data error")
            return
        }
        ensureRecordColumn(tableName: tableName, db: db)
        for dic in dataList {
            db.execute("INSERT INTO \(tableName) (date, rawData, record) VALUES (?,?,?)",
                       params: [MKValid.safeString(dic["date"]),
                                MKValid.safeString(dic["rawData"]),
                                recordJSON(from: dic)])
        }
        db.close()
        if let sucBlock = sucBlock {
            MKLoRaSwiftDispatchMainSafe {
                sucBlock()
            }
        }
    }

    /// 读取同步数据
    public class func readDataList(databaseName: String,
                                   tableName: String,
                                   sucBlock: (([[String: Any]]) -> Void)?,
                                   failedBlock: ((NSError) -> Void)?) {
        let dbPath = MKPath.filePath(databaseName)
        guard let db = MKLoRaSwiftSQLiteDatabase(path: dbPath) else {
            operationFailedBlock(failedBlock, msg: "get data error")
            return
        }
        ensureRecordColumn(tableName: tableName, db: db)
        var tempDataList: [[String: Any]] = []
        let result = db.query("SELECT * FROM \(tableName)")
        for row in result {
            if let resultDic = dict(fromRecordJSON: row["record"]) {
                tempDataList.append(resultDic)
            } else {
                tempDataList.append([
                    "date": row["date"] ?? "",
                    "rawData": row["rawData"] ?? "",
                ])
            }
        }
        db.close()
        if let sucBlock = sucBlock {
            MKLoRaSwiftDispatchMainSafe {
                sucBlock(tempDataList)
            }
        }
    }

    /// 清空数据表
    public class func clearDataTable(databaseName: String, tableName: String) -> Bool {
        guard let db = MKLoRaSwiftSQLiteDatabase(path: MKPath.filePath(databaseName)) else {
            return false
        }
        let success = db.execute("DELETE FROM \(tableName)")
        db.close()
        return success
    }

    private class func operationFailedBlock(_ block: ((NSError) -> Void)?, msg: String) {
        guard let block = block else { return }
        let error = NSError(domain: "com.moko.databaseOperation",
                            code: -111111,
                            userInfo: ["errorInfo": msg])
        MKLoRaSwiftDispatchMainSafe {
            block(error)
        }
    }

    private class func ensureRecordColumn(tableName: String, db: MKLoRaSwiftSQLiteDatabase) {
        let columns = db.query("PRAGMA table_info(\(tableName))")
        let hasRecord = columns.contains { ($0["name"] ?? "") == "record" }
        if !hasRecord {
            db.execute("ALTER TABLE \(tableName) ADD COLUMN record text")
        }
    }

    private class func recordJSON(from dic: [String: Any]) -> String {
        guard JSONSerialization.isValidJSONObject(dic),
              let data = try? JSONSerialization.data(withJSONObject: dic, options: []),
              let json = String(data: data, encoding: .utf8) else {
            return ""
        }
        return json
    }

    private class func dict(fromRecordJSON json: String?) -> [String: Any]? {
        guard let json = json, !json.isEmpty, let data = json.data(using: .utf8) else {
            return nil
        }
        guard let obj = try? JSONSerialization.jsonObject(with: data, options: []),
              let dic = obj as? [String: Any] else {
            return nil
        }
        return dic
    }
}
