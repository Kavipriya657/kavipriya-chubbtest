# Dev Environment Test Plan — Local → Azure AKS

Target: Azure Dev. Ubuntu VM (1 vCPU, 2 GB RAM), app deployed to Azure Kubernetes Service (AKS).
Stack (from repo): Java 21, Spring Boot 3.4.5, embedded Tomcat, Spring Security (HTTP Basic),
Spring Data JPA on **in-memory H2** (`jdbc:h2:mem:day02`), `ddl-auto: update`, **no Actuator**.

Goal: explicit scenarios to verify the code that passes locally also behaves correctly on Dev.
These are environment/integration checks — separate from the functional ACs.

---

## 0. 🔴 BLOCKERS — these will break on AKS even though local is green

| # | Blocker | Why local hides it | Test / fix to verify |
|---|---------|--------------------|----------------------|
| B1 | **In-memory H2 (`jdbc:h2:mem`)** | Locally there's one process, so the single in-memory DB "just works". On AKS each pod has its **own** H2; data is lost on every restart/rollout, and the email-uniqueness/identity logic is **per-pod**, so two replicas disagree. | Provision an external DB for Dev (Azure Database for PostgreSQL Flexible Server). Verify the app starts against it, schema is created, and data survives a pod restart and exists identically across 2 replicas. |
| B2 | **No Actuator + `anyRequest().authenticated()`** | Locally you hit endpoints manually with credentials. On AKS, k8s liveness/readiness probes have **no health endpoint** to call; and because every path requires auth, any probe target returns **401** → pod never becomes Ready → CrashLoopBackOff. | Add `spring-boot-starter-actuator`, expose `/actuator/health/liveness` & `/readiness`, and **permit them unauthenticated** in `SecurityConfig`. Verify probes return 200 without credentials. |
| B3 | **CPU architecture mismatch (arm64 → amd64)** | Building the image on an Apple-Silicon Mac defaults to `linux/arm64`. AKS nodes are `amd64`. The pod fails with `exec format error`. | Build/push for `linux/amd64` (`docker buildx build --platform linux/amd64`). Verify the image runs on an amd64 node. |

---

## 1. Build & artifact parity

| Step | What to verify | Expected |
|------|----------------|----------|
| 1.1 | `./mvnw clean verify` on a clean checkout (not just IDE run) | Build + tests pass reproducibly |
| 1.2 | Build the container for **linux/amd64** (see B3) | Image runs on an amd64 node without `exec format error` |
| 1.3 | Same JDK 21 base image as expected on Dev (e.g. `eclipse-temurin:21-jre`) | No "works on JDK X locally" drift |
| 1.4 | Image pushed to ACR and pullable by AKS (imagePullSecret / managed identity) | `kubectl get pods` shows no `ImagePullBackOff` |
| 1.5 | Default charset is UTF-8 in the container (JDK 18+ default, but confirm) | Unicode names (see functional EDGE-09) persist correctly |

## 2. Database & persistence (B1)

| Step | What to verify | Expected |
|------|----------------|----------|
| 2.1 | App boots against external Postgres via env (`SPRING_DATASOURCE_URL/USERNAME/PASSWORD`) | Starts cleanly, no H2 fallback |
| 2.2 | Schema creation on a real DB (H2 dialect ≠ Postgres) | `users` table + unique email constraint created; `ddl-auto` behavior is acceptable (prefer Flyway/Liquibase for Dev) |
| 2.3 | Data survives a pod restart / rollout | Updated profile still present after `kubectl rollout restart` |
| 2.4 | 2 replicas share state | A profile updated via pod A is visible via pod B; email uniqueness enforced across pods (ties to risk R2/R3) |
| 2.5 | Hikari pool sizing vs DB max connections with N pods | No connection exhaustion under N replicas |
| 2.6 | DB unreachable at startup | Pod reports **not ready** (not a misleading "Ready"); recovers when DB returns |

## 3. Configuration & secrets

| Step | What to verify | Expected |
|------|----------------|----------|
| 3.1 | All env-specific config is **externalized** (ConfigMap/Secret/env), not baked into `application.yaml` | DB URL, creds, profile come from k8s, override the packaged defaults |
| 3.2 | Spring profile for Dev (`SPRING_PROFILES_ACTIVE=dev`) | Dev-specific settings load |
| 3.3 | DB credentials & the Basic-auth user come from a **k8s Secret** | No secrets in the image or git |
| 3.4 | `DataSeeder` behavior on Dev | Decide: gate it behind a profile so it does **not** seed the weak demo user (`password123`) into a shared environment |
| 3.5 | `format_sql: true` / verbose SQL logging | Turn down for Dev to avoid noisy logs and CPU overhead on 1 vCPU |

## 4. Kubernetes runtime — probes & lifecycle (B2)

| Step | What to verify | Expected |
|------|----------------|----------|
| 4.1 | Liveness/readiness/startup probes configured against actuator health | Pod becomes Ready; not killed mid-boot |
| 4.2 | **startupProbe** with generous `failureThreshold` (slow boot on 1 vCPU) | JVM finishes starting before liveness begins; no CrashLoopBackOff |
| 4.3 | Probe endpoints permitted **without** auth | Probes get 200, not 401 |
| 4.4 | Readiness gated on DB health | Pod leaves rotation if DB is down |
| 4.5 | Graceful shutdown (`server.shutdown=graceful`, `terminationGracePeriodSeconds`) | In-flight PUT completes during rolling deploy; readiness flips on SIGTERM |
| 4.6 | Container port (8080) matches Service `targetPort` | Traffic routes to the app |

## 5. Resource limits — 1 vCPU / 2 GB RAM

| Step | What to verify | Expected |
|------|----------------|----------|
| 5.1 | JVM respects cgroup memory limits (JDK 21 is container-aware) | Heap sized from the pod limit, not the node |
| 5.2 | Set pod requests/limits and `-XX:MaxRAMPercentage` (e.g. 60–75%) | No `OOMKilled`; headroom for non-heap/metaspace |
| 5.3 | Startup time under 1 vCPU (CPU throttling) | Boot completes within startupProbe budget |
| 5.4 | Behavior under memory pressure (load while near the limit) | No OOMKill loops; GC stable |
| 5.5 | Replica count vs node capacity (2 GB total) | Pods actually schedule; no `Pending`/eviction |
| 5.6 | Thread pool / Tomcat defaults sane for 1 vCPU | No CPU saturation under expected Dev load |

## 6. Networking, TLS & ingress

| Step | What to verify | Expected |
|------|----------------|----------|
| 6.1 | Service → pod reachable inside cluster | `kubectl port-forward` to `/actuator/health` returns 200 |
| 6.2 | Ingress + TLS termination (ties to risk R10) | `/api/profile` only reachable over HTTPS; Basic creds never sent in clear |
| 6.3 | Auth works end-to-end through ingress | `PUT /api/profile` with Basic auth returns 200 via the public URL |
| 6.4 | 401 path through ingress | Unauthenticated request returns 401 (ingress doesn't mask it) |

## 7. Observability

| Step | What to verify | Expected |
|------|----------------|----------|
| 7.1 | Logs go to **stdout/stderr** (k8s log collection) | `kubectl logs` shows app logs; no file-only logging |
| 7.2 | Startup/error logs visible on Dev | Failures (e.g. DB connect) are diagnosable from logs |
| 7.3 | Timestamps are UTC / consistent (error body uses `Instant.now()`) | No timezone confusion between local and Dev |

## 8. Functional smoke on Dev (parity with local)

| Step | What to verify | Expected |
|------|----------------|----------|
| 8.1 | `GET /api/profile` (authenticated) via Dev URL | 200, correct profile (ties to EDGE-13) |
| 8.2 | `PUT /api/profile` happy path via Dev URL | 200, updated fields (AC-02) |
| 8.3 | Validation error path | 400 with standard error body (AC-17) |
| 8.4 | Email conflict path with real DB unique constraint | 409 — and **not** a 500 (ties to risk R2) |
| 8.5 | Unicode name persists round-trip through Postgres | Stored/returned exactly (EDGE-09) |

---

## Suggested order of execution
1. Fix & verify the **3 blockers** (B1 external DB, B2 actuator+probe auth, B3 amd64 image).
2. Section 1–4 (build, DB, config, probes) — gets a healthy pod.
3. Section 5 (resources) — keeps it healthy under the 1 vCPU / 2 GB limits.
4. Section 6–8 (networking, observability, functional smoke) — confirms parity with local.

> Note: in-memory H2 + multiple replicas also invalidates the email-uniqueness assumptions
> behind the functional ACs (AC-05/07/08) and risks R2/R3 — those ACs are only meaningful
> once a shared external DB is in place.
