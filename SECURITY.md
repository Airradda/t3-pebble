# Security

This source-only fork has no designated support email or private vulnerability-reporting channel. The upstream author’s support address is not a contact for this fork. Do not post sensitive vulnerability details, tokens, pairing codes, private conversations, or reachable private server addresses in public issues.

This fork does not publish releases or promise security support. Review source changes and rebuild locally as needed.

The phone stores a bearer token locally. Use the least T3 permissions needed. Forgetting a connection removes the app's saved connection and pending reply; revoke the corresponding session in T3 to invalidate server access. Revocation and token expiry are controlled by your T3 server.
