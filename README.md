# AegisZT — AI-Powered Zero Trust Network Security & Intelligent Threat Detection Platform

An enterprise-style full-stack **Zero Trust Network Security & SOC Monitoring Platform** built with **React + Tailwind CSS + Recharts** (frontend) and **Python FastAPI + MySQL 8 (SQLAlchemy + PyMySQL + Alembic) + WebSockets + ReportLab** (backend).

> **Simulation Notice:** All network segments (`Admin`, `Employee`, `Finance`, `Guest`, `Database`), packet flows, device quarantine states, and automated containment actions operate strictly in software and the configured database. This platform never modifies host network interfaces, routers, or firewalls, and never automatically blocks real-world IP addresses.

---

## Core & Upgraded Capabilities

### Preserved Zero Trust Foundation
- **Zero Trust Login Gateway** with Email OTP MFA, endpoint device certificate attestation, and consent-based location verification.
- **Role-Based Access Control (RBAC)** enforced on the backend across `admin`, `security_analyst`, `finance`, `employee`, and `guest`.
- **Admin Full Control Center** with pending user Allow/Deny approvals, per-user segment permissions, activity/location dossiers, and emergency non-admin lockdown.
- **User & Endpoint Device Management** with 4-point posture verification (`disk_encrypted`, `edr_active`, `os_patched`, `cert_valid`) and device quarantine.
- **5-Segment Microsegmentation Simulator & Policy Engine** (`Admin`, `Employee`, `Finance`, `Guest`, `Database`) with SVG topology visualization.
- **AI-Assisted 6-Factor Risk Engine** (`backend/app/risk_engine.py`), **Continuous Session Verification**, **JWT Session Management**, and **SHA-256 Hash-Chained Audit Logs**.

### Enterprise Real-Time & MySQL Upgrade
1. **Zero Dummy / Zero Fabricated Telemetry**: Removed hardcoded demo rosters, fake statistics, baseline chart boosts, and synthetic generators. Empty database tables accurately display `0` or `"No records available"`.
2. **Real-Time Date, Time & IST Conversion**: Server timestamps are stored in UTC (`utcnow()`), live login and `logout_at` timestamps are recorded across sessions and login history, and all frontend timestamps render in `Asia/Kolkata` (`IST (UTC+05:30)`) or the user's local timezone alongside a 1-second ticking clock.
3. **Consent-Based Real User Location Detection**: Uses the HTML5 Browser Geolocation API strictly with explicit user consent (`latitude`, `longitude`, accuracy, city/state/country), optional IP approximate fallback for public IPs only (never inventing locations when permission is denied or unavailable), and Haversine (`> 100 km`) unusual location-shift alerting.
4. **MySQL 8 Database + SQLAlchemy Pooling + Alembic**: Upgraded primary persistence from SQLite to MySQL 8 using PyMySQL, connection pooling (`pool_pre_ping=True`), clean HTTP `503` connection error handling, environment-variable credentials, and **Alembic** schema migrations across all 14 core tables (`users`, `devices`, `sessions`, `login_history`, `security_events`, `access_policies`, `microsegmentation_logs`, `risk_assessments`, `audit_logs`, `notifications`, `otp_verifications`, `user_locations`, `threat_indicators`, `automated_responses`).
5. **Real-Time SOC Alert System (`WebSockets`)**: Authenticated `/ws/soc` channel pushing instant security alerts, live unread notification counters, toast alerts, and resolution events.
6. **Email OTP Multi-Factor Authentication**: Cryptographically secure 6-digit OTPs (`secrets`), salted HMAC-SHA256 storage, expiry, attempt limits, single-use replay protection, resend cooldown, and SMTP env configuration.
7. **User Activity & Login Intelligence**: Searchable MySQL login/logout history, risk filters, suspicious flags, and user forensic dossiers.
8. **Automated Threat Response Engine**: Rule-driven cooldown-protected actions (`ALLOW_MONITOR`, `REQUIRE_STEP_UP`, `RESTRICT_AND_ALERT`, `REVOKE_SESSION`, `QUARANTINE_DEVICE`, `DENY_ACCESS`) with Admin manual overrides.
9. **Threat Intelligence & Anomaly Detection**: IP IOC ledger (`AbuseIPDB` / `VirusTotal` env integration or local DB checks) plus NumPy Z-score & Cosine behavioral anomaly analysis.
10. **Executive PDF Reports (`ReportLab`) & Database Snapshot Backups**: Date-range PDF security exports and SHA-256 checksummed MySQL JSON/SQLite snapshots with confirmation-gated restore.

---

## Local Development Setup (MySQL 8)

### Prerequisites
- Python 3.11+ (tested on Python 3.13.3)
- Node.js 18+ (tested on Node v22.14.0)
- MySQL Server 8.0+ running on `localhost:3306`

### 1. Configure Environment Variables
Copy `.env.example` to `.env` in the repository root and set your MySQL credentials and `JWT_SECRET_KEY`:

```env
DB_HOST=localhost
DB_PORT=3306
DB_NAME=aegiszt
DB_USER=root
DB_PASSWORD=your_mysql_password
```

*(Never commit `.env` or hardcode database passwords in source files.)*

### 2. Install Dependencies
```powershell
# Backend
cd backend
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt

# Frontend
cd ..\frontend
npm install
```

### 3. Initialize MySQL Database & Run Alembic Migrations
Create the database in MySQL 8 and apply migrations:
```powershell
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS aegiszt CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
cd backend
.\.venv\Scripts\python.exe -m alembic upgrade head
```

### 4. Inspect & Safely Migrate Genuine Records from Legacy SQLite
Your original `backend/zero_trust.db` is preserved intact and is **never deleted automatically**:

```powershell
cd backend

# Dry-run: identify seeded sample records vs genuine registered users/devices
.\.venv\Scripts\python.exe -m scripts.cleanup_and_migrate --dry-run

# Execute migration into MySQL (keeps existing genuine accounts/devices/policies)
.\.venv\Scripts\python.exe -m scripts.cleanup_and_migrate --migrate

# Optional: exclude seeded 'admin' and promote one of your genuine accounts to admin
.\.venv\Scripts\python.exe -m scripts.cleanup_and_migrate --migrate --remove-seeded-admin --promote-admin Nagesh109
```

*(For a completely fresh MySQL instance with zero legacy data, optionally set `BOOTSTRAP_ADMIN_USERNAME`, `BOOTSTRAP_ADMIN_EMAIL`, and `BOOTSTRAP_ADMIN_PASSWORD` in `.env` before first backend startup.)*

### 5. Start Locally
- **Backend**: `cd backend && .\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8000`
- **Frontend**: `cd frontend && npm run dev`

Open **http://127.0.0.1:5173** for the AegisZT Dashboard and **http://127.0.0.1:8000/docs** for interactive Swagger API documentation.

---

## Docker Compose Deployment (MySQL 8 + Backend + Frontend)

1. Copy `.env.example` to `.env` and set strong `JWT_SECRET_KEY` and `DB_PASSWORD` values.
2. Build and launch all 3 containers (`mysql:8.0`, `backend`, `frontend`):
   ```bash
   docker compose up --build -d
   ```
3. Access the platform:
   - **Frontend Dashboard & Nginx Proxy**: `http://localhost:3000`
   - **Backend FastAPI & Swagger UI**: `http://localhost:8000/docs`
   - **Health Check**: `http://localhost:8000/api/health`
4. Stop containers (preserving MySQL data & backup volumes):
   ```bash
   docker compose down
   ```

---

## Running Automated Tests

```powershell
cd backend
.\.venv\Scripts\python.exe -m pytest -v
```

Frontend production build verification:
```powershell
cd frontend
npm run build
```
