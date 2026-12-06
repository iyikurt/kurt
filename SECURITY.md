# Security policy

## Supported versions

Kurt is young. Only the latest release gets security fixes; upgrade to it
(`kurt version` shows what you run, the releases are on
[GitHub](https://github.com/iyikurt/kurt/releases)).

## Reporting a vulnerability

Please do not open a public issue for a security problem.

Report it privately: on the repository's **Security** tab, choose
**Report a vulnerability**
(<https://github.com/iyikurt/kurt/security/advisories/new>).

Include what you found, the Kurt version, and the smallest app or request
that shows it. If you have a fix in mind, say so.

## What to expect

- An answer within a few days.
- The report stays private until a fix is released.
- A fixed release, and a published advisory that credits you, unless you
  prefer not to be named.

## Scope

In scope: code in this repository, such as CSRF protection, sessions and
cookies, password handling, the generated authentication, file uploads, the
database layer and the `kurt` CLI.

Out of scope: bugs in an application built with Kurt, and in iyi, iyi-web
or other dependencies; report those to their own projects.
