# BUMILOGI Guru

The teacher app (Android, Flutter).

```sh
flutter pub get
flutter run --dart-define=API_URL=http://$(hostname -I | awk '{print $1}'):3000   # needs `bun dev` in web/
flutter analyze && flutter test
```

Fonts in `assets/fonts/` are Unbounded and Lexend under the SIL Open Font License (`OFL-*.txt`).
