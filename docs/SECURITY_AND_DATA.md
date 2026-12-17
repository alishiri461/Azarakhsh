# Security and Local Data

- The game is offline-first and has no account, analytics or remote service dependency in this scaffold.
- Save data is local under user:// and schema-versioned.
- Never store credentials, signing keys or secrets in the repository.
- Treat save files as untrusted input: validate schema and bounds before applying gameplay state.
- Android package identity, signing configuration and backup policy require an explicit release review.
