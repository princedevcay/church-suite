# Security

## Posture and scope

Risk tier **HIGH**, mode **FULL** (`security-baseline.yaml`, schema 2.3, version 0.1.0). Reasons: accounts for many churches with owner and staff roles, Paystack payments, recordings of church services (which can reveal religious belief), caption text sent to an outside AI provider, signed installers that run on church computers, and a public repository.

State: **APPROVED** by Prince Caleb on 23 Dec 2026 (13:11 UTC), version 0.1.0, digest `711abc2a156962db3635bda31bb7ef8255f7a0eda79162c004335ae8f3554b58` (also in `.opskeep/elliot/approved-digest-0.1.0.txt`). Scope: `development` and `staging:sample-churches-only`. Development is **UNLOCKED**; deployment stays **LOCKED** until a test setup exists and Caleb says yes to it. Production is not in scope and needs its own approval. Nothing here has been built or tested, so every control is PLANNED and every gate is NOT_YET_BUILT.

## Assurance targets and standards

OWASP ASVS 5.0 Level 2, SLSA build level 2, SLSA source level 3 (protected main branch, protected history, required checks). Controls carry references to OWASP Top 10 2025, OWASP LLM Top 10 2025, OWASP Agentic Top 10 2026, NIST SSDF 1.1, SLSA 1.2 and CISA Secure by Design. These show which topics are covered; they are not a claim of conformance. The crosswalk was verified on 2 Oct 2026.

## Supply chain and vulnerability management

Lockfiles, Dependabot weekly, merges blocked on HIGH or worse findings, Actions pinned to commit SHAs, a CycloneDX SBOM and build provenance per release, signed builds (Azure Trusted Signing on Windows, Developer ID and notarization on Mac) with a SHA-256 manifest the app checks before updating. Speech model files are hash-checked before first use. Fixes within 14 days; the latest and previous release get security fixes. GitHub Actions has been blocked by a billing issue since 17 Dec 2026, so no release or CI gate runs until it is fixed.

## Regulatory context

Proposed statuses (Caleb decides by approving this version; not legal advice):

| Regime | Status |
|---|---|
| Ghana Data Protection Act 2012 (Act 843) | Applicable: personal data, recordings as special data, transfer to UK hosting, registration to check before production |
| Privacy laws of churches abroad (UK GDPR, EU GDPR) | Not applicable to this scope (sample churches only); reassess before production |
| PCI DSS | Not applicable: card data only on Paystack's hosted checkout |
| Paystack merchant terms | Applicable (test mode in this scope) |
| Supabase terms and DPA | Applicable |
| AI provider terms | Applicable: no training on inputs required |
| Apple Developer Program agreement | Applicable as design; account not opened (DEC-001) |
| Azure Trusted Signing terms | Applicable as design; eligibility not checked (DEC-001) |
| Song lyric copyright (for example CCLI) | Applicable to each church; the app records CCLI numbers, grants nothing |
| Bible translation copyright | Applicable to each church; sample data uses public-domain translations |
| NDI and DeckLink SDK licences | Not applicable: not in v1 |

## Baseline controls

38 controls across all 18 domains. Highlights:

- **Tenant isolation:** every row and file scoped by church with row-level security, default deny, service key only on the server, tested with two sample churches (CTL-AUTHZ-001).
- **Accounts:** email confirmation, Turnstile, rate limits, breached-password check; authenticator app required for the church owner and platform admin, optional for staff (CTL-AUTH-001, CTL-AUTH-002).
- **Limits on the server:** 4 staff logins, 2 seats, 4 computers per church (CTL-AUTHZ-003).
- **Desk computers:** per-computer credential in the system keychain, revocable, 30 days offline before a check-in is needed (CTL-SES-001).
- **Payments:** signed, replay-safe Paystack webhooks re-checked with Paystack; prices from the server (CTL-API-002).
- **Phone remotes:** off by default, code or QR pairing, church network only, fixed actions (CTL-AUTH-003, CTL-API-003).
- **Files:** type and size checks, SVG refused or sanitised, safe XML parsing, signed short-lived links for recordings (CTL-FILE-001, CTL-FILE-002, CTL-INP-001).
- **Translation:** only caption text leaves the church, no tools, injected text translated not obeyed, cost caps with a breaker (CTL-AI-001 to CTL-AI-003).
- **On screen:** voice scripture accuracy setting and check-first mode; black screen one press away (CTL-AI-004).
- **Service never stops:** Screen, Sound and Cameras never wait on the network (CTL-ERR-001).
- **Data:** recordings 2 days by default, stats 90 days, captions not stored; export, then deletion 30 days after a church leaves (CTL-DATA-001).
- **Public repo:** no church data, recordings, LCA details, keys or .env files; secret scanning on every push (CTL-GOV-002, CTL-SEC-001).

## Identity, data, and boundaries

Identities: church owner, staff, registered desk computer, paired phone, platform admin (Caleb), release pipeline, translation gateway, recorder worker, and coding agents (branches only, no production secrets, Caleb merges). Eight trust boundaries, including the church-to-church tenant boundary (TB-007) and the public build to church computers (TB-008). The Church Suite recorder is a separate server: it never touches LCA's recorder or MySQL tables.

## Gates and evidence

GATE-001 approval before implementation; GATE-002 pull request checks (secret scan, dependency gate, tests, tenant isolation, permission matrix); GATE-003 release build (signing, SBOM, provenance, model manifest); GATE-004 deploy (Caleb's yes, environment separation, headers, rollback). All NOT_YET_BUILT. No evidence exists yet.

## Known risks and open decisions

- DEC-001: opening and paying for the Apple Developer Program and Azure Trusted Signing accounts (Caleb's separate decision). Until then, test builds are unsigned and only for sample churches.
- DEC-002: where the Church Suite recorder runs (proposed: a new droplet separate from LCA's).
- DEC-003: which AI provider does translation.
- Speech recognition on old PCs is untested; the recorder costs money per server; church lyric and Bible licences are each church's responsibility.

### Account attack
Lock the account, end its sessions, revoke its computers, tell the owner, check the event log.
### Payments
Pause plan changes, check Paystack's dashboard against the webhook log, rotate the webhook secret if signatures failed.
### Translation
Switch translation off for the church or for all; captions continue in the original language.
### Recorder
Free disk by removing the oldest recordings first; check the recorder service for the missed church.
### Tenant isolation
Any failing isolation test blocks merge; if seen in a running setup, take the API offline for that table and investigate before reopening.

## Reporting and response

Report a security problem through GitHub private vulnerability reporting on princedevcay/church-suite, or email hello@princecaleb.dev. Please don't open a public issue. Incident steps: revoke affected computers and sessions, rotate keys, pause translation and recording, tell affected churches, then write a short review with a test so it cannot happen again.
