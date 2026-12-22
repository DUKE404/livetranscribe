# Snapwit

15 szybkich gier umysłowych na Androida. Flutter, offline, bez serwera, 7 języków.

| Chcę… | Plik |
|---|---|
| wiedzieć, co jest gotowe | [PROJECT_STATUS.md](PROJECT_STATUS.md) |
| zobaczyć, co muszę zrobić sam | [OWNER_ACTIONS.md](OWNER_ACTIONS.md) |
| wydać aplikację lub aktualizację | [DEPLOYMENT.md](DEPLOYMENT.md) |
| skonfigurować reklamy, zakupy i pomiary | [MONETIZATION.md](MONETIZATION.md) |
| przepisać formularze Play Console | [docs/PLAY_CONSOLE.md](docs/PLAY_CONSOLE.md) |
| zorganizować test z 12 osobami | [docs/TESTERS.md](docs/TESTERS.md) |
| nagrać filmy i zdobyć pierwszych graczy | [docs/MARKETING.md](docs/MARKETING.md) |
| sprawdzić rynek i konkurencję | [docs/RESEARCH.md](docs/RESEARCH.md) |
| policzyć przychody | [docs/FINANCE.md](docs/FINANCE.md) |
| zrozumieć decyzje i plany | [DECISIONS.md](DECISIONS.md), [ROADMAP.md](ROADMAP.md) |
| pracować nad kodem | [CLAUDE.md](CLAUDE.md) |

## Uruchomienie

Potrzebne: Flutter 3.50.4, JDK 21, Android SDK 36.

```
flutter pub get
flutter run --flavor dev --dart-define-from-file=config/dev.json
```

Wersja `dev` ma osobny identyfikator (`app.snapwit.game.dev`) i pokazuje wyłącznie testowe reklamy Google.

Font Archivo: licencja OFL (`assets/fonts/OFL.txt`). Dźwięki, ikony gier i grafiki powstały w tym projekcie.
