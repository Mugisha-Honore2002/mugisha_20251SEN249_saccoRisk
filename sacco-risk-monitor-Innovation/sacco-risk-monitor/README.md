# SACCO Micro-Loan and Risk Monitor

React + Tailwind frontend and Node.js/Express API for the existing Oracle SACCO database.

## Requirements
- Node.js 20+
- Oracle Database with your project PDB open
- `MUGISHA_ADMIN` (or another application account) with SELECT privileges on the project tables
- Oracle Client is **not required** when using node-oracledb Thin mode with a supported Oracle database.

## 1. Configure the backend
```powershell
cd server
Copy-Item .env.example .env
```
Edit `.env` with the database host, port, service name, username and password. Use the service name for your project PDB, not `CDB$ROOT`.

## 2. Start the backend
```powershell
npm install
npm run dev
```
API: http://localhost:5000  
Health check: http://localhost:5000/api/health

## 3. Start React
Open another terminal:
```powershell
cd client
npm install
npm run dev
```
Open the Vite URL printed in the terminal (normally http://localhost:5173).

## Current implementation
- Oracle connection pool and health check
- Read-only data endpoints for the known project tables
- Dashboard table counts
- Dynamic tables for members, loans, repayments, risk assessments and arrears alerts
- Search/filter in the frontend table views
- Responsive navigation and dashboard layout

## Important database integration note
The conversation export confirms these 14 Oracle tables:
`SECTOR`, `ACTIVITY`, `BRANCH`, `LOAN_PRODUCT`, `LOAN`, `MEMBER`,
`LOAN_BORROWER`, `TAG`, `LOAN_TAG`, `GUARANTOR`,
`REPAYMENT_SCHEDULE`, `REPAYMENT`, `RISK_ASSESSMENT`, `ARREARS_ALERT`.

The export does not contain the final column definitions or the exact PL/SQL procedure/package signatures. Therefore this starter deliberately uses safe read-only `SELECT *` queries for table browsing. It does not guess INSERT/UPDATE/DELETE statements or call PL/SQL routines with invented parameter lists. Once the final DDL and package specification are supplied, wire member/loan/payment forms to the exact columns and procedure signatures.

## Security before deployment
- Do not commit `.env`.
- Do not expose the Oracle database directly to the internet.
- Add authentication/authorization before using real SACCO data.
- Restrict the database account to only the privileges the application needs.

## Authentication and user roles

The API creates an `APP_USERS` table on first startup. Registration is limited to exactly one `ADMIN` and two `SUPERVISOR` accounts. Set `ADMIN_SIGNUP_CODE`, `SUPERVISOR_SIGNUP_CODE`, and a random `JWT_SECRET` (at least 32 characters) in `server/.env`; the registration code is required to sign up. Passwords are hashed with bcrypt and API routes require a JWT after login.

Copy `server/.env.example` to `server/.env` and fill in your Oracle credentials and private registration codes. The Oracle account must be able to create tables in its PDB. If it cannot, connect as SYS to the SACCO PDB and run `server/SETUP_USERS.sql` (adjust the tablespace quota if your default tablespace is not `USERS`). Then run `npm install` in `server` and `client`, and start both with `npm run dev`.

The data API supports list/create/update for allowlisted resources; delete is restricted to ADMIN. Updates/deletes require a single-column primary key. The browser data screen exposes add/edit/delete actions; supervisors will receive a permission error if they attempt delete. The existing database table definitions determine which fields are required and whether a row can be inserted. Protect `.env` and never commit registration codes or database passwords.
