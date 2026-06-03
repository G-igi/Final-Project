# Rick and Morty – aplikacja mobilna (Flutter)

Aplikacja mobilna napisana we **Flutterze**, wyświetlająca dane o postaciach
z serialu *Rick and Morty*. Dane pobierane są z publicznego REST API:
[rickandmortyapi.com](https://rickandmortyapi.com).

Projekt zaliczeniowy realizujący wymagania podstawowe na ocenę 4.0.

## Funkcjonalności

- **Lista postaci** – ekran główny prezentujący postacie (zdjęcie, imię, status, gatunek).
- **Ekran szczegółów** – pełne informacje o wybranej postaci (płeć, pochodzenie, lokalizacja, liczba odcinków).
- **Dwa różne zapytania REST**:
  - pobranie listy postaci (`GET /api/character`),
  - pobranie szczegółów pojedynczej postaci (`GET /api/character/{id}`).
- **Tryb offline** – pobrane dane zapisywane są w lokalnej bazie **SQLite**
  (`sqflite`). Przy braku internetu aplikacja wyświetla dane z pamięci lokalnej
  oraz informację o trybie offline.
- **Obsługa stanu ładowania** – wskaźnik postępu podczas pobierania danych.
- **Obsługa błędów** – czytelny komunikat dla użytkownika z możliwością ponowienia próby.
- **Paginacja** – automatyczne doładowywanie kolejnych postaci podczas przewijania.
- **Odświeżanie** – ręczne (przycisk w pasku oraz gest „pull-to-refresh").

## Struktura projektu

```
lib/
├── main.dart                       # punkt wejścia, motyw aplikacji
├── models/
│   └── character.dart              # model danych + serializacja JSON / SQLite
├── services/
│   ├── api_service.dart            # zapytania REST do API
│   └── database_service.dart       # lokalna baza danych SQLite (cache / offline)
├── screens/
│   ├── characters_list_screen.dart # ekran listy postaci
│   └── character_detail_screen.dart# ekran szczegółów postaci
└── widgets/
    ├── character_card.dart         # karta postaci na liście
    └── error_view.dart             # widok błędu z przyciskiem ponowienia
```

## Użyte biblioteki

| Biblioteka | Zastosowanie |
|---|---|
| `http` | zapytania REST do API |
| `sqflite` + `path` | lokalna baza danych (tryb offline) |
| `cached_network_image` | pobieranie i cache'owanie zdjęć postaci |

## Uruchomienie

1. Zainstaluj zależności:
   ```bash
   flutter pub get
   ```
2. Uruchom aplikację (na emulatorze lub urządzeniu):
   ```bash
   flutter run
   ```

> Wymagany jest **Flutter SDK** oraz uprawnienie `INTERNET` w pliku
> `android/app/src/main/AndroidManifest.xml`.

## API

Aplikacja korzysta z [The Rick and Morty API](https://rickandmortyapi.com) –
publicznego REST API niewymagającego autoryzacji.
