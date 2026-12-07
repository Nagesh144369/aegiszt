# AegisZT — API Documentation (v4.0.0)

Interactive OpenAPI/Swagger documentation is automatically served by FastAPI at:
- **Swagger UI:** `http://127.0.0.1:8000/docs`
- **ReDoc:** `http://127.0.0.1:8000/redoc`
- **OpenAPI JSON:** `http://127.0.0.1:8000/openapi.json`

All protected HTTP endpoints require `Authorization: Bearer <jwt>`. The WebSocket endpoint `/ws/soc` authenticates via `?token=<jwt>` or `Authorization: Bearer <jwt>`. Every request undergoes **Zero Trust Continuous Verification** (JWT signature, active MySQL 8 session check, account approval/status check, bound device quarantine check, and session risk ceiling check).

---

## 1. Health
| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `GET` | `/api/health` | Public | Returns API health, version, WebSocket path, and simulation status. |

## 2. Authentication, Email OTP MFA & Session Lifecycle
| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `GET` | `/api/auth/mfa-config` | Public | Returns non-secret Email OTP and SMTP configuration flags. |
| `GET` | `/api/auth/demo-devices` | Public | Lists sample registered device fingerprints for login attestation. |
| `POST` | `/api/auth/register` | Public | Registers a new user identity (`pending_approval` until Admin ALLOW). |
| `POST` | `/api/auth/otp/request` | Public | Step 1 of Email OTP MFA: verifies password and dispatches 6-digit OTP via SMTP or offline demo outbox. |
| `POST` | `/api/auth/otp/resend` | Public | Resends OTP with configurable cooldown enforcement (`429` if too soon). |
| `POST` | `/api/auth/otp/verify` | Public | Step 2 of Email OTP MFA: verifies single-use OTP, checks device trust, scores risk, and issues JWT. |
| `POST` | `/api/auth/login` | Public | Direct login endpoint (supports demo MFA or inline `otp_challenge_id`+`otp_code`; enforces Email OTP when `EMAIL_OTP_REQUIRED=true`). |
| `GET` | `/api/auth/me` | Bearer | Returns active user profile, bound device posture, and session state. |
| `POST` | `/api/auth/logout` | Bearer | Immediately revokes the active JWT session in MySQL and records `logout_at`. |

## 3. Dashboards & Telemetry
| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `GET` | `/api/dashboard/overview` | Bearer | Aggregated KPI summary, risk trend, risk breakdown, segment decisions, and recent events. |
| `GET` | `/api/dashboard/soc-advanced` | Bearer | All 10 Advanced SOC KPIs and 6 interactive chart datasets. |
| `GET` | `/api/dashboard/user-status` | Bearer | Personal trust score, segment access matrix, and live user status board. |

## 4. Admin Control Center & User Management (RBAC)
| Method | Endpoint | Roles | Description |
|---|---|---|---|
| `GET` | `/api/admin/overview` | `admin` | Approval queue, access control matrix, and unified activity stream. |
| `GET` | `/api/admin/users/{user_id}/activity` | `admin` | Complete user activity dossier. |
| `POST` | `/api/admin/users/{user_id}/decision` | `admin` | Allow, Deny, or Suspend user access (revokes sessions immediately). |
| `POST` | `/api/admin/sessions/revoke-all-non-admin` | `admin` | Emergency lockdown revoking all non-admin sessions. |
| `GET` | `/api/users` | Any authenticated | Lists all user identities with live login states. |
| `POST` | `/api/users` | `admin` | Creates a new user identity. |
| `PATCH` | `/api/users/{id}` | `admin` | Updates role, segment, MFA flag, or account status. |
| `POST` | `/api/users/{id}/force-logout` | `admin`, `security_analyst` | Revokes all active sessions for target user. |
| `DELETE` | `/api/users/{id}` | `admin` | Deletes a user identity (cannot delete self). |

## 5. Device Verification, Access Policies & Microsegmentation
| Method | Endpoint | Roles | Description |
|---|---|---|---|
| `GET` | `/api/devices` | Any authenticated | Lists registered devices and compliance posture scores. |
| `POST` | `/api/devices` | `admin`, `security_analyst` | Registers a new managed device. |
| `PATCH` | `/api/devices/{id}` | `admin`, `security_analyst` | Updates compliance flags or trust status. |
| `POST` | `/api/devices/{id}/verify` | `admin`, `security_analyst` | Runs 4-point Zero Trust posture verification. |
| `POST` | `/api/devices/{id}/quarantine` | `admin`, `security_analyst` | Quarantines endpoint and revokes bound sessions. |
| `GET` / `POST` / `PATCH` / `DELETE` | `/api/policies` | Read: any; Write: `admin`/`security_analyst`; Delete: `admin` | Priority-ordered microsegmentation policy CRUD. |
| `GET` / `POST` | `/api/microsegmentation/segments`, `/simulate`, `/history` | Any authenticated | Simulated 5-segment topology & policy evaluator. |

## 6. Real-Time WebSocket SOC Alerts & Event Monitoring
| Method | Endpoint | Roles | Description |
|---|---|---|---|
| `WS` | `/ws/soc?token=<jwt>` | Authenticated JWT | Real-time WebSocket stream pushing `soc_alert`, `security_event`, and `security_event_resolved` events. |
| `GET` | `/api/alerts` | Any authenticated (scoped) | Lists SOC alerts (`severity`, `resolved`, `unread_only`, `search`) + unread/critical counters. |
| `PATCH` | `/api/alerts/{id}/read` | Any authenticated (scoped) | Marks an alert as read. |
| `POST` | `/api/alerts/mark-all-read` | Any authenticated | Marks visible alerts as read. |
| `PATCH` | `/api/alerts/{id}/resolve` | `admin`, `security_analyst` | Marks an alert resolved and broadcasts update over WebSockets. |
| `POST` | `/api/alerts/test` | `admin`, `security_analyst` | Triggers a simulated live SOC alert broadcast. |
| `GET` | `/api/monitoring/events` | Any authenticated | Lists security events (`severity`, `resolved`). |
| `PATCH` | `/api/monitoring/events/{id}/resolve` | `admin`, `security_analyst` | Marks a security event resolved. |
| `GET` | `/api/monitoring/audit-logs` | Any authenticated | Lists SHA-256 hash-chained tamper-evident audit logs. |

## 7. Login Intelligence & User Activity Tracking
| Method | Endpoint | Roles | Description |
|---|---|---|---|
| `GET` | `/api/login-history` | `admin`, `security_analyst` | Searchable login history with `username`, `risk_level`, `success`, `suspicious_only`, `date_from`, `date_to`, `search`. |
| `GET` | `/api/login-history/me` | Any authenticated | Returns caller's own login history. |
| `GET` | `/api/login-history/investigate/{username}` | `admin`, `security_analyst` | Full user login & security activity investigation dossier. |

## 8. AI Risk Assessment, Anomaly Detection & Threat Intelligence
| Method | Endpoint | Roles | Description |
|---|---|---|---|
| `GET` / `POST` | `/api/risk/assessments`, `/analyze` | Any authenticated | 6-factor explainable AI risk scoring engine. |
| `GET` | `/api/anomalies` | `admin`, `security_analyst` | Behavioral anomaly detection history & summary statistics. |
| `POST` | `/api/anomalies/analyze` | `admin`, `security_analyst` | Runs statistical Z-score + Cosine + 6-factor anomaly analysis. |
| `GET` | `/api/threat-intel/indicators`, `/stats` | `admin`, `security_analyst` | Threat intelligence IOC ledger and statistics. |
| `POST` | `/api/threat-intel/lookup`, `/indicators` | `admin`, `security_analyst` | Checks IP reputation (external API if configured or simulated feed) / adds IOC. |

## 9. Automated Threat Response Engine
| Method | Endpoint | Roles | Description |
|---|---|---|---|
| `GET` | `/api/automated-responses` | `admin`, `security_analyst` | Lists executed, suppressed, and overridden automated decisions. |
| `POST` | `/api/automated-responses/evaluate` | `admin`, `security_analyst` | Evaluates a scenario through configured response rules with cooldown check. |
| `POST` | `/api/automated-responses/{id}/override` | `admin` | Manually overrides an automated decision (optionally restoring simulated device). |
| `GET` / `POST` / `PATCH` | `/api/automated-responses/rules` | Read: `admin`/`security_analyst`; Write: `admin` | Manages automated response rules & cooldowns. |

## 10. Sessions, PDF Security Reports, Database Backups & Settings
| Method | Endpoint | Roles | Description |
|---|---|---|---|
| `GET` / `POST` | `/api/sessions`, `/verify`, `/{id}/revoke` | Read/Verify: auth; Revoke: `admin`/`security_analyst` | Continuous verification & session revocation. |
| `GET` | `/api/reports/preview` | `admin` | Previews report counts and dynamic recommendations for a date range. |
| `GET` | `/api/reports/security-pdf` | `admin` | Generates & streams downloadable ReportLab PDF security report (`date_from`, `date_to`). |
| `GET` / `POST` | `/api/backups` | `admin` | Lists backup history and creates manual database snapshots (MySQL JSON / SQLite online). |
| `POST` | `/api/backups/{id}/verify` | `admin` | Validates SHA-256 checksum and structural table integrity. |
| `POST` | `/api/backups/{id}/restore` | `admin` | Confirmation-gated restoration (`confirm=true`, `confirmation_phrase="RESTORE DATABASE"`). |
| `GET` | `/api/backups/{id}/download` | `admin` | Downloads an authorized backup file. |
| `GET` / `PATCH` | `/api/settings` | `admin` | Manages auto-backup schedule, Email OTP policy, response engine toggle, threat intel mode, and anomaly threshold. |

## 11. Real User Location Detection (Consent-Controlled)
| Method | Endpoint | Roles | Description |
|---|---|---|---|
| `POST` | `/api/location/capture` | Any authenticated | Records browser GPS location (only with explicit `consent_granted=true`), handles denied permissions honestly without inventing coordinates, and runs Haversine (`>100 km`) unusual shift detection. |
| `GET` | `/api/location/ip-lookup` | Public | Optional approximate IP-based geolocation fallback for public IPs only (returns unavailable for private/loopback IPs). |
| `GET` | `/api/location/me` | Any authenticated | Returns authenticated caller's own recorded location history. |
| `GET` | `/api/location/users` | `admin`, `security_analyst` | Admin/analyst-restricted visibility across all users' recorded location and consent telemetry. |
