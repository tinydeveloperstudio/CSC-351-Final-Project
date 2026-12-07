require("dotenv").config();

const express = require("express");
const cors = require("cors");
const helmet = require("helmet");
const rateLimit = require("express-rate-limit");
const mysql = require("mysql2/promise");

const app = express();
const PORT = Number(process.env.PORT || 3000);
const MAX_ROWS = Math.min(Math.max(Number(process.env.MAX_ROWS || 500), 1), 2000);
const QUERY_TIMEOUT_MS = Math.min(Math.max(Number(process.env.QUERY_TIMEOUT_MS || 10000), 1000), 60000);
const MAX_SQL_LENGTH = 20000;
const MAX_PARAMS = 100;

const allowedOrigins = (process.env.CLIENT_ORIGIN || "http://localhost:5500,http://127.0.0.1:5500")
  .split(",").map(value => value.trim()).filter(Boolean);

app.use(helmet());
app.use(cors({
  origin(origin, callback) {
    // Requests without an Origin header (health checks, curl) are permitted.
    if (!origin || allowedOrigins.includes(origin)) return callback(null, true);
    return callback(new Error("Origin is not allowed by CORS"));
  }
}));
app.use(express.json({ limit: "1mb" }));
app.use("/api", rateLimit({ windowMs: 60 * 1000, limit: 120, standardHeaders: "draft-7", legacyHeaders: false }));

const pool = mysql.createPool({
  host: process.env.DB_HOST || "127.0.0.1",
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME || "root-graduateSchoolDatabase",
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  multipleStatements: false,
  supportBigNumbers: true,
  bigNumberStrings: true,
  dateStrings: true
});

function validateReadOnlySelect(input) {
  if (typeof input !== "string" || !input.trim()) {
    throw new Error("Provide a SQL SELECT statement.");
  }

  let sql = input.trim();
  if (sql.length > MAX_SQL_LENGTH) throw new Error(`SQL is too long (maximum ${MAX_SQL_LENGTH} characters).`);

  // Allow one optional trailing semicolon only. Reject comments to keep validation predictable.
  if (/--|\/\*|\*\/|#/.test(sql)) throw new Error("SQL comments are not accepted by this API.");
  sql = sql.replace(/;\s*$/, "");
  if (sql.includes(";")) throw new Error("Only one SQL statement is allowed.");
  if (!/^SELECT\b/i.test(sql)) throw new Error("Only read-only SELECT statements are allowed.");

  // Extra guardrails. A MySQL account with SELECT-only grants is still mandatory.
  const blocked = /\b(INSERT|UPDATE|DELETE|REPLACE|DROP|ALTER|CREATE|TRUNCATE|RENAME|GRANT|REVOKE|CALL|DO|HANDLER|LOAD_FILE|OUTFILE|DUMPFILE|INTO|SLEEP|BENCHMARK|GET_LOCK|RELEASE_LOCK|IS_FREE_LOCK|RELEASE_ALL_LOCKS)\b/i;
  if (blocked.test(sql)) throw new Error("The query contains a blocked SQL operation or function.");
  if (/@|\\bFOR\\s+UPDATE\\b|\\bLOCK\\s+IN\\s+SHARE\\s+MODE\\b/i.test(sql)) {
    throw new Error("User variables and locking clauses are not permitted.");
  }

  // Enforce a server-side row cap, including when the submitted query has a larger LIMIT.
  const limitMatch = sql.match(/\bLIMIT\s+(\d+)(?:\s*,\s*(\d+)|\s+OFFSET\s+(\d+))?\s*$/i);
  if (limitMatch) {
    const isOffsetCountForm = limitMatch[2] !== undefined;
    const count = Number(isOffsetCountForm ? limitMatch[2] : limitMatch[1]);
    if (!Number.isSafeInteger(count) || count < 0) throw new Error("Invalid LIMIT value.");
    if (count > MAX_ROWS) {
      if (isOffsetCountForm) {
        sql = sql.replace(/\bLIMIT\s+\d+\s*,\s*\d+\s*$/i, match => match.replace(/,\s*\d+\s*$/, `, ${MAX_ROWS}`));
      } else {
        sql = sql.replace(/\bLIMIT\s+\d+(\s+OFFSET\s+\d+)?\s*$/i, match => match.replace(/^LIMIT\s+\d+/i, `LIMIT ${MAX_ROWS}`));
      }
    }
  } else if (/\bLIMIT\b/i.test(sql)) {
    throw new Error("Use a numeric LIMIT with an optional OFFSET.");
  } else {
    sql += ` LIMIT ${MAX_ROWS}`;
  }
  return sql;
}

app.get("/api/health", async (_req, res) => {
  try {
    await pool.query("SELECT 1 AS ok");
    res.json({ status: "ok", database: "connected" });
  } catch (error) {
    console.error("Health check failed:", error.message);
    res.status(503).json({ status: "error", database: "unavailable" });
  }
});

app.post("/api/query", async (req, res) => {
  try {
    const { sql, params = [] } = req.body || {};
    if (!Array.isArray(params)) {
      return res.status(400).json({ error: "`params` must be an array." });
    }
    if (params.length > MAX_PARAMS) {
      return res.status(400).json({ error: `A maximum of ${MAX_PARAMS} query parameters is allowed.` });
    }

    const safeSql = validateReadOnlySelect(sql);
    const [rows, fields] = await pool.query(
      { sql: safeSql, timeout: QUERY_TIMEOUT_MS },
      params
    );

    res.json({
      columns: (fields || []).map(field => field.name),
      rows
    });
  } catch (error) {
    const clientError = /Provide a SQL|SQL is too long|SQL comments|Only one SQL|Only read-only|blocked SQL|User variables|Invalid LIMIT|params` must|maximum of/i.test(error.message);
    if (clientError) return res.status(400).json({ error: error.message });
    if (error.code === "PROTOCOL_SEQUENCE_TIMEOUT" || error.code === "ETIMEDOUT") {
      return res.status(408).json({ error: "The query exceeded the allowed execution time." });
    }
    console.error("Query failed:", error.code || "", error.message);
    return res.status(500).json({ error: "The query could not be completed. Check the API server logs and database configuration." });
  }
});

app.use((error, _req, res, _next) => {
  if (error.message === "Origin is not allowed by CORS") {
    return res.status(403).json({ error: "This frontend origin is not allowed by the API." });
  }
  console.error("Request error:", error.message);
  res.status(400).json({ error: "Invalid request." });
});

async function shutdown() {
  console.log("\nShutting down API…");
  await pool.end();
  process.exit(0);
}
process.on("SIGINT", shutdown);
process.on("SIGTERM", shutdown);

app.listen(PORT, () => {
  console.log(`Graduate School API listening at http://localhost:${PORT}`);
  console.log(`Allowed frontend origins: ${allowedOrigins.join(", ")}`);
});
