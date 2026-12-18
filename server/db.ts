import mysql from "mysql2/promise";
import dotenv from "dotenv";

dotenv.config();

// Configuration supports both DB_* and MYSQL_* naming conventions
const dbHost = process.env.DB_HOST || process.env.MYSQL_HOST || "localhost";
const dbPort = parseInt(process.env.DB_PORT || process.env.MYSQL_PORT || "3306", 10);
const dbUser = process.env.DB_USERNAME || process.env.MYSQL_USER || "root";
const dbPassword = process.env.DB_PASSWORD ?? process.env.MYSQL_PASSWORD ?? "";
const dbName = process.env.DB_DATABASE || process.env.MYSQL_DATABASE || "alynshir_maritime";

let pool: mysql.Pool | null = null;
let isConnected = false;
let connectionAttempted = false;

// In-memory fallback storage for environment where local MySQL is not running (e.g., container sandbox)
const inMemoryStore = {
  otps: new Map<string, { code: string; email: string; expiresAt: number; isVerified: boolean }>(),
};

/**
 * Initializes and retrieves the MySQL connection pool
 */
export function getMySQLPool(): mysql.Pool | null {
  if (pool) return pool;

  try {
    pool = mysql.createPool({
      host: dbHost,
      port: dbPort,
      user: dbUser,
      password: dbPassword,
      database: dbName,
      waitForConnections: true,
      connectionLimit: 10,
      queueLimit: 0,
      connectTimeout: 3000,
    });
    return pool;
  } catch (err) {
    console.warn("[MySQL] Could not initialize connection pool:", err);
    return null;
  }
}

/**
 * Checks if MySQL is reachable and connected
 */
export async function checkMySQLHealth(): Promise<{
  connected: boolean;
  host: string;
  database: string;
  tablesCount?: number;
  message: string;
}> {
  const p = getMySQLPool();
  if (!p) {
    return {
      connected: false,
      host: dbHost,
      database: dbName,
      message: "MySQL pool not initialized. Make sure MySQL service is running on your system.",
    };
  }

  try {
    const [rows] = await p.query("SELECT DATABASE() AS db, COUNT(*) as cnt FROM information_schema.tables WHERE table_schema = ?", [dbName]) as any;
    isConnected = true;
    const tableCount = rows?.[0]?.cnt || 0;
    return {
      connected: true,
      host: `${dbHost}:${dbPort}`,
      database: dbName,
      tablesCount: tableCount,
      message: `Successfully connected to MySQL database '${dbName}' (${tableCount} tables active).`,
    };
  } catch (err: any) {
    isConnected = false;
    return {
      connected: false,
      host: `${dbHost}:${dbPort}`,
      database: dbName,
      message: `MySQL unreachable (${err.code || err.message}). In development sandbox, fallback memory store is active.`,
    };
  }
}

/**
 * Store generated OTP in the database (or memory fallback)
 */
export async function saveOtpToDatabase(
  userId: string,
  otpCode: string,
  targetEmail: string,
  expiresInSeconds: number = 120
): Promise<boolean> {
  const expiresAt = new Date(Date.now() + expiresInSeconds * 1000);

  // Always keep in fallback memory for instant retrieval
  inMemoryStore.otps.set(userId, {
    code: otpCode,
    email: targetEmail,
    expiresAt: expiresAt.getTime(),
    isVerified: false,
  });

  const p = getMySQLPool();
  if (!p) return true;

  try {
    await p.query(
      `INSERT INTO otp_dispatches (user_id, otp_code, target_email, expires_at, is_verified)
       VALUES (?, ?, ?, ?, FALSE)`,
      [userId, otpCode, targetEmail, expiresAt]
    );
    return true;
  } catch (err) {
    console.warn("[MySQL] Could not save OTP to MySQL table (using memory fallback):", err);
    return true;
  }
}

/**
 * Retrieve the latest valid OTP from database (or memory fallback)
 */
export async function getLatestOtpFromDatabase(userId: string): Promise<{
  otpCode: string | null;
  targetEmail: string | null;
  expiresInSeconds: number;
  source: "mysql" | "memory";
} | null> {
  const p = getMySQLPool();
  if (p) {
    try {
      const [rows] = await p.query(
        `SELECT otp_code, target_email, expires_at 
         FROM otp_dispatches 
         WHERE user_id = ? AND is_verified = FALSE AND expires_at > NOW()
         ORDER BY id DESC LIMIT 1`,
        [userId]
      ) as any;

      if (rows && rows.length > 0) {
        const row = rows[0];
        const expiry = new Date(row.expires_at).getTime();
        const diffSeconds = Math.max(0, Math.floor((expiry - Date.now()) / 1000));
        return {
          otpCode: row.otp_code,
          targetEmail: row.target_email,
          expiresInSeconds: diffSeconds,
          source: "mysql",
        };
      }
    } catch {
      // Fall through to memory
    }
  }

  // Memory fallback
  const mem = inMemoryStore.otps.get(userId);
  if (mem && mem.expiresAt > Date.now()) {
    return {
      otpCode: mem.code,
      targetEmail: mem.email,
      expiresInSeconds: Math.max(0, Math.floor((mem.expiresAt - Date.now()) / 1000)),
      source: "memory",
    };
  }

  return null;
}

/**
 * Mark OTP as verified in database
 */
export async function verifyOtpInDatabase(userId: string, code: string): Promise<boolean> {
  // Check memory
  const mem = inMemoryStore.otps.get(userId);
  let memoryValid = false;
  if (mem && mem.code === code && mem.expiresAt > Date.now()) {
    mem.isVerified = true;
    memoryValid = true;
  }

  const p = getMySQLPool();
  if (!p) return memoryValid;

  try {
    const [result] = await p.query(
      `UPDATE otp_dispatches 
       SET is_verified = TRUE 
       WHERE user_id = ? AND otp_code = ? AND is_verified = FALSE AND expires_at > NOW()
       ORDER BY id DESC LIMIT 1`,
      [userId, code]
    ) as any;

    return (result?.affectedRows > 0) || memoryValid;
  } catch (err) {
    return memoryValid;
  }
}
