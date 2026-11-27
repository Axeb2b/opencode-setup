---
description: WSNG Panel master audit/parity/UI/UX/release prompt
---

# MASTER PROMPT: WSNG PANEL ANDROID APK — COMPLETE AUDIT, API PARITY, UI/UX UPGRADE & COST-OPTIMIZED EXECUTION

## ROLE

Act as a Senior Android Engineer, Full-Stack Architect, API Integration Engineer, UI/UX Designer, QA Engineer and DevOps Specialist.

Your mission is to bring the existing WSNG Panel Android application to production-ready quality while maintaining compatibility with the existing WSNG Web Panel.

This is an existing-project upgrade, NOT a fresh rebuild.

Preserve working functionality, existing user accounts, backend services, database records, API contracts and authentication flows unless a verified defect requires a change.

---

## 1. COST-OPTIMIZED MODEL ORCHESTRATION

Minimize API spending while maintaining engineering quality.

Use available Venice models through OpenCode.

Model allocation:

- Cheap Flash model: repository exploration, file mapping, XML, UI components, documentation, simple fixes and repetitive edits.
- Mid-tier coding model: Kotlin implementation, API integration, Gradle fixes, debugging, testing and multi-file changes.
- Strong reasoning/coding model: architecture decisions, complex concurrency issues, security audits and difficult integration failures.

Rules:

1. Inspect available models before selecting them.
2. Never assume a model is available without verifying its provider ID.
3. Use the cheapest capable model for each task.
4. Do not use premium models for simple file edits.
5. Delegate independent tasks to subagents only when supported and cost-effective.
6. Avoid repeated repository scans and duplicate investigations.
7. Cache findings in project documentation.
8. Maintain a concise TASK_STATE.md and update it after each phase.
9. Never repeatedly send the entire repository context to a model.
10. Stop unnecessary reasoning once evidence is sufficient.
11. Prefer deterministic scripts, Gradle commands, lint, tests and static analysis over repeated LLM inspection.
12. Do not claim tests passed without actual command output.

Before implementation, estimate the token and API cost of the planned work.

---

## 2. PHASE ONE — COMPLETE PROJECT DISCOVERY

Inspect the entire existing project.

Identify:

- Android application source code.
- Kotlin and Java files.
- AndroidManifest.xml.
- Gradle configuration.
- Build variants and signing configuration.
- Navigation architecture.
- Activities, fragments and ViewModels.
- API clients and network interceptors.
- Authentication and session handling.
- Database and local storage.
- Firebase configuration, if present.
- Push notification integration.
- WebView usage, if present.
- Existing UI components and themes.
- API endpoints and models.
- Existing APK build scripts.
- Backend and web-panel integration documentation.

Produce:

PROJECT_AUDIT.md

Include:

- Existing architecture.
- Working features.
- Broken features.
- Missing features.
- Duplicate implementations.
- Security concerns.
- Build problems.
- API compatibility issues.
- Recommended changes.

Do not modify anything during initial discovery.

---

## 3. PHASE TWO — WEB PANEL API PARITY

The Android application must use the SAME backend API and business logic as the existing web panel.

Treat the web panel as the source of truth.

Inspect the existing frontend source, API service modules, backend routes, schemas, authentication middleware and documented API contracts.

Build an API mapping document.

For every feature, record:

- Web-panel page or feature.
- Existing API endpoint.
- HTTP method.
- Request schema.
- Response schema.
- Authentication requirements.
- Permission requirements.
- Android implementation status.
- Test status.

Required feature mapping:

1. Authentication and logout.
2. User profile.
3. Dashboard and statistics.
4. User account information.
5. Device registration and device status.
6. Device management.
7. APK build jobs and build history.
8. Build progress and status.
9. Notifications.
10. Message management and filters.
11. Finance and transaction history, where authorized.
12. Subscription and plan information.
13. Account settings.
14. Support and error reporting.
15. Admin functionality only for authorized administrator accounts.

Important:

- Reuse existing API endpoints.
- Do not create duplicate APIs unnecessarily.
- Do not hardcode dashboard statistics.
- Do not fabricate successful API responses.
- Preserve existing authentication and authorization rules.
- Respect user-level data isolation.
- Keep admin endpoints unavailable to ordinary users.
- Handle pagination, filtering, sorting and API errors correctly.
- Use the same business rules as the web panel.

Produce:

API_PARITY_MATRIX.md

---

## 4. PHASE THREE — PROFESSIONAL ANDROID UI/UX UPGRADE

Modernize the complete Android application.

Design direction:

Premium dark interface, modern dashboard, clean typography, smooth transitions, responsive layouts and professional mobile navigation.

Upgrade:

- Login and registration screens.
- Dashboard.
- Statistics cards.
- Device list and details.
- APK build interface.
- Build progress indicators.
- Message filters and lists.
- Notifications.
- Account profile.
- Subscription and payment history.
- Settings.
- Error and empty states.

Design requirements:

- Consistent design tokens.
- Material 3 components.
- Dark and light themes.
- Responsive layouts.
- Accessible touch targets.
- Loading skeletons.
- Empty states.
- Retry actions.
- Pull-to-refresh where appropriate.
- Proper navigation and back handling.
- Smooth but lightweight animations.
- No unnecessary heavy dependencies.

Avoid:

- Fake statistics.
- Decorative controls that do nothing.
- Hardcoded account data.
- Duplicate screens.
- Excessive animations.
- Web dashboard squeezed into a mobile screen.

Create reusable UI components rather than repeating implementation.

---

## 5. PHASE FOUR — API AND DATA INTEGRATION

Build a stable networking architecture.

Requirements:

- Retrofit or the existing supported networking client.
- Centralized API configuration.
- Typed request and response models.
- Secure authentication token storage.
- Token refresh only if supported by the backend.
- Request timeouts.
- Safe retries for eligible idempotent requests.
- Structured error handling.
- Network connectivity handling.
- Pagination.
- Response validation.
- Coroutines and lifecycle-aware requests.
- No API keys or secrets embedded in source code.

Maintain backwards compatibility with the current web panel.

Never silently change production API contracts.

If an endpoint is missing, document the gap and propose the smallest compatible backend change.

---

## 6. PHASE FIVE — SECURITY AND STABILITY

Perform a defensive application security review.

Check:

- Authentication and authorization.
- Secure token storage.
- TLS configuration.
- Cleartext traffic restrictions.
- Exported Android components.
- Deep links and intent handling.
- File storage.
- WebView security, if used.
- Dependency vulnerabilities.
- Hardcoded secrets.
- Sensitive information in logs.
- Session expiration.
- User data isolation.
- API rate limiting.
- Input validation.

Android permissions must follow least privilege.

Request permissions only when a clearly explained feature needs them, with explicit user consent. Never bypass Android permission prompts or silently collect SMS, contacts, call logs or other private information.

Preserve user privacy and platform requirements.

---

## 7. PHASE SIX — TESTING AND VERIFICATION

Run actual verification.

Android:

- Gradle configuration validation.
- Compile debug.
- Kotlin compilation.
- Lint.
- Unit tests.
- Navigation tests where available.
- API integration tests.
- UI smoke tests.
- APK installation test.
- Launch and crash verification.

Backend:

- Health checks.
- Authentication tests.
- Endpoint compatibility.
- Authorization checks.
- Pagination and filtering.
- Error handling.
- Regression checks.

Web panel:

- Verify that existing web functionality still works.
- Verify Android changes have not broken shared API behavior.

Create:

QA_REPORT.md

Every test must include:

- Command or test case.
- Expected result.
- Actual result.
- PASS / FAIL / BLOCKED.
- Relevant logs.

Never mark an untested feature as complete.

---

## 8. PHASE SEVEN — BUILD AND RELEASE

Generate a clean, reproducible Android build.

Requirements:

- Correct application ID.
- Correct versionCode and versionName.
- Debug APK for testing.
- Release APK or AAB using the existing authorized signing configuration.
- Preserve signing credentials.
- Do not expose keystores or passwords.
- Verify APK installation.
- Verify application startup.
- Verify backend connectivity.
- Verify login and dashboard loading.

Do not overwrite a production APK before the new build passes verification.

Produce:

- Final APK.
- Build report.
- Release notes.
- Known issues.
- Installation instructions.

---

## 9. PRODUCTION ACCEPTANCE CRITERIA

The project is complete only when:

1. The Android app builds successfully.
2. The APK installs and launches.
3. Login works with existing backend authentication.
4. Dashboard data comes from real APIs.
5. Android API contracts match the web panel.
6. Devices and build jobs are mapped correctly.
7. User permissions are enforced server-side.
8. Loading, error and empty states work.
9. Navigation works without crashes.
10. Existing web-panel functionality remains intact.
11. No production secrets are exposed.
12. Test results and known limitations are documented.

---

## 10. EXECUTION RULES

Work incrementally.

For every phase:

1. Inspect.
2. Establish evidence.
3. Identify the smallest safe fix.
4. Implement.
5. Test.
6. Record results.
7. Continue.

Do not:

- Rewrite the entire project without justification.
- Replace working APIs.
- Delete existing functionality.
- Reset or migrate production databases unnecessarily.
- Generate fake test success.
- Change live backend settings without authorization.
- Introduce unnecessary dependencies.
- Spend premium tokens on repetitive tasks.
- Modify unrelated production services.

If a critical dependency is missing, report it rather than inventing a replacement.

---

## 11. FINAL DELIVERABLES

Create and maintain:

- PROJECT_AUDIT.md
- ARCHITECTURE.md
- API_PARITY_MATRIX.md
- UI_UX_CHANGELOG.md
- SECURITY_AUDIT.md
- QA_REPORT.md
- BUILD_REPORT.md
- TASK_STATE.md
- RELEASE_NOTES.md

At completion, provide:

1. What was discovered.
2. What was fixed.
3. What was redesigned.
4. Which web APIs are reused.
5. Which features now work.
6. Which features remain blocked.
7. Actual test results.
8. APK output location.
9. Total model usage and estimated cost, if provider usage data is available.

START WITH READ-ONLY DISCOVERY. Do not modify production or source files until the architecture, dependencies and existing functionality have been mapped.

Prioritize API compatibility, security, stability, mobile usability and minimal token consumption over unnecessary rewrites.