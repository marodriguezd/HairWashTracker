# Provenance

Vendored 2026-12-20 by the maintainer's order: this set is part of
the project (see the "Project skill set" section in AGENTS.md), not
an external extra. Licences were verified against each source
repository at vendoring time, and every vendored file is
byte-identical to the pinned revision.

| Skills | Source | Revision | Licence |
|---|---|---|---|
| flutter-add-widget-test, flutter-apply-architecture-best-practices, flutter-build-responsive-layout, flutter-fix-layout-issues, flutter-implement-json-serialization, flutter-setup-localization | https://github.com/flutter/agent-plugins (formerly flutter/skills; the repository was renamed and its history preserved — the old URL redirects) | 4525385100af3536abbe04230bcf2fea265ae56d | BSD-3-Clause (LICENSE.flutter-skills) |
| dart-use-pattern-matching, dart-run-static-analysis | https://github.com/dart-lang/skills | f8b0bb938461e87c0fd0bd440f9777b7febc6c76 | BSD-3-Clause (LICENSE.dart-lang-skills) |
| flutter-animations | https://github.com/madteacher/mad-agents-skills | 2fb67e384c6d91f32025bd96400d33b73f21bdc7 | MIT (LICENSE.mad-agents-skills) |
| material-expressive-skill (skill version 0.2.0) | https://github.com/asimawdah/material-expressive-skill | 626f534195c1699164db05b2c23ae078ff7d779f | MIT (material-expressive-skill/LICENSE) |
| hairwashtracker-frosted-glass | Project-owned — authored in this repository from HairWashTracker's own frosted island implementation; no upstream exists | — | Project-owned |

Selection notes (the full audit is the maintainer's record, 2026-12-20):
the set keeps only what fits this app. Deliberately excluded:
flutter-add-widget-preview and flutter-add-integration-test (neither
Widget Previews nor a Dart integration-test suite are part of this
project's workflow), flutter-drift (this app persists JSON over
shared_preferences, not Drift), flutter-setup-declarative-routing and
flutter-use-http-package (the app is local-first: no router package,
no HTTP), and catalogue entries that would duplicate a skill already
in the set.

Update by re-vendoring from upstream and bumping the revision here;
do not edit a vendored skill in place — local adaptations belong in
AGENTS.md or in a project-owned skill under a different name.
