# Web documentation

**Scope:** Static site and future browser-client boundary.

**Documentation reviewed:** November 29, 2026; hosting was not inspected or changed.

The current repository contains a static introduction page, local images, videos, and authoring
tools. It does not implement an editable personal workspace, login, offline outbox, or private
cross-device synchronization. Recordings and illustrations demonstrate product ideas and historical
app captures; they are not browser implementation evidence.

- [Site README](../README.md): preview command, media provenance, and publication review.
- [Shared platform status](../../Doc/Platform-Status.md): iOS, Windows, and web capabilities.
- [Shared design](../../Doc/Design/README.md): common planning intent and platform-specific evidence.
- [Connected roadmap](../../Doc/Strategy/Architecture/Connected-Multiplatform-Roadmap.md): future browser storage, account, and synchronization acceptance.
- [Documentation ownership](../../Doc/Documentation-Map.md): maintenance and synchronization workflow.

Run a static server from the repository root with `python3 -m http.server 8000 --directory .`.
Publishing or changing live hosting is a separate action; documentation synchronization does neither.
