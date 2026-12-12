import { withConnection } from "../config/db.js";
import { TABLES } from "../data/tables.js";

export async function getDashboard(req, res, next) {
  try {
    const result = await withConnection(async (connection) => {
      const entries = await Promise.all(
        Object.entries(TABLES).map(async ([key, table]) => {
          const r = await connection.execute(
            `SELECT COUNT(*) AS TOTAL FROM ${table}`,
            [],
            { outFormat: 4002 }
          );
          return [key, Number(r.rows[0].TOTAL)];
        })
      );
      return Object.fromEntries(entries);
    });
    res.json({ success: true, counts: result });
  } catch (error) { next(error); }
}
