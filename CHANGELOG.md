# Journal des modifications

Toutes les versions publiées, générées depuis les messages de commit
([Conventional Commits](https://www.conventionalcommits.org/fr/)).

## 0.2.0 — 2026-12-10

### Nouveautés

- **server** : Bootstrap FastAPI server with health and info endpoints
- **app** : Bootstrap Flutter client with design system and i18n
- **app** : Add code size checker for functions, classes and files
- **server** : Commit OpenAPI schema and check it is up to date
- **server** : Relay Google device sign-in without storing tokens
- **server** : Identify the signed-in account with GET /v1/me
- **app** : Add auth domain model
- **app** : Guard every route behind authentication
- **app** : Model device sign-in and session restore use cases
- **app** : Call the sign-in server and keep the session in secure storage
- **app** : Add the code sign-in screen behind the welcome button
- **app** : Keep the session open by renewing the access token
- **app** : Send the access token and replay once after a 401
- **app** : Ask to sign in again when the session expires
- **app** : Open the privacy policy, legal notice and accessibility statement without signing in
- **server** : Log requests with a truncated IP and keep logs 30 days
- **server** : Revoke the Google token at sign-out with POST /v1/auth/revoke
- **app** : Sign out after confirmation, erasing the session and revoking access
- **app** : Give each account its own encrypted database, named by an HMAC
- **app** : Open the account space at sign-in and lock it otherwise
- **app** : Erase the account space on request at sign-out, key first
- **app** : Offer to delete local data in the sign-out dialog, with its size
- **app** : Show the signed-in channel and switch account from home
- **server** : Adopt a contract-first OpenAPI 3.1 API with problem+json errors
- **server** : Add a hardened Docker image, smoke-tested and scanned in CI

### Corrections

- **server** : Write OpenAPI schema with LF line endings
- **app** : Drop a token renewal that finishes after the session changed
- **app** : Count the space size without following links
- **repo** : Generate a changelog that passes markdownlint

### Documentation

- Add Claude directives and per-theme conventions
- Split repo into app/ and server/, adopt Gitflow
- Add ADRs 0001-0002 and document CI, hooks and metrics
- Add project specification and domain glossary
- Merge project specification into a single document
- Add ADR 0003 for OAuth device flow relayed by the server
- Accept ADR 0003
- Add the GDPR processing registry and data map
- Add ADR 0004 on the GDPR-compliant server access log
- Renumber the server access log ADR to 0005
- Relay token revocation through the server and add the sign-out scenario
- Add ADR 0006 on encrypted local spaces per account
- Add the account switch scenario and record local spaces in the GDPR registry
- Add the sign-out erase scenario and record on-request deletion
- Add the account switch scenario and explain the channel choice
- Quote the channel name placeholder in REC-AUTH-010

### CI et build

- Add GitHub Actions pipeline, Dependabot and lefthook hooks
- Publish releases minimally from a vX.Y.Z tag on main
- **app** : Install libsecret for the Linux build
