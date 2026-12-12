import "dotenv/config";
import app from "./app.js";
import { startPool, closePool } from "./config/db.js";

const port = Number(process.env.PORT || 5000);
try {
  await startPool();
  app.listen(port, () => console.log(`SACCO API running at http://localhost:${port}`));
} catch (error) {
  console.error("Could not connect to Oracle. Check server/.env and make sure your PDB is open.");
  console.error(error.message);
  process.exit(1);
}

process.on("SIGINT", async () => { await closePool(); process.exit(0); });
process.on("SIGTERM", async () => { await closePool(); process.exit(0); });
