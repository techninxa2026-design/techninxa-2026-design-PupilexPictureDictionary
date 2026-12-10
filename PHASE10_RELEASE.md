# Final integration and release gate

## Commit plan (implemented on feat/pupilex-app)
1. Project foundation, theme, validated local data model.
2. Learning engine, persistence, audio and adaptive scheduling.
3. Shared widgets and graded exercise views.
4. Session runner, scoring and results.
5. Home, library, explorer and onboarding.
6. Advanced games, progress and settings.
7. Android configuration, icons, resource scripts and CI.
8. Analyzer fixes, lifecycle and responsive regressions.
9. CI failure corrections and current documentation.

Conventional commits preserve the implementation history. Open a draft PR into main while verification is incomplete. Only mark ready and merge after the exact latest head passes required analysis, tests and Android build checks. Do not force-push or bypass failures.

## Release checklist
- [ ] All CI checks pass on current PR head.
- [ ] Full authorized local resource-pack test passes.
- [ ] Real Android device tests at compact and larger sizes, light/dark, larger text, TalkBack and reduced motion.
- [ ] Microphone permission grant/denial, offline recognition, TTS and lifecycle checked.
- [ ] All intended graded pictures and scene hotspots editorially approved.
- [ ] Local progress persistence and upgrade behavior checked; old PDF-based storage migration is not implemented.
- [ ] Signed release APK/AAB built and signature verified with existing appropriate private signing identity.
- [ ] App content, branding and distribution rights reviewed.
- [ ] Real screenshots and store listing reviewed.
- [ ] Main merged only after CI success, then main CI verified.

No production-readiness claim is made on a partial or cancelled CI run. No full asset APK is published by public CI.
