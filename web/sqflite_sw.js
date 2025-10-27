// SQLite Web Worker for sqflite_common_ffi_web
// This worker handles SQLite database operations in the browser

importScripts('https://cdn.jsdelivr.net/npm/sql.js@1.8.0/dist/sql-wasm.js');

let db = null;

self.addEventListener('message', async function(e) {
  const { id, method, args } = e.data;
  
  try {
    let result;
    
    switch (method) {
      case 'init':
        if (!db) {
          const SQL = await initSqlJs({
            locateFile: file => `https://cdn.jsdelivr.net/npm/sql.js@1.8.0/dist/${file}`
          });
          db = new SQL.Database();
        }
        result = true;
        break;
        
      case 'execute':
        if (db) {
          const [sql, params] = args;
          if (sql.trim().toLowerCase().startsWith('select')) {
            const stmt = db.prepare(sql);
            result = [];
            while (stmt.step()) {
              result.push(stmt.getAsObject());
            }
            stmt.free();
          } else {
            db.run(sql, params);
            result = { changes: db.getRowsModified(), insertId: db.lastInsertRowid };
          }
        }
        break;
        
      default:
        throw new Error(`Unknown method: ${method}`);
    }
    
    self.postMessage({ id, result });
  } catch (error) {
    self.postMessage({ id, error: error.message });
  }
});