# Laborator nr. 3 — Fitness App (Varianta 3)

Aplicație Flutter cu **State Management (BLoC / Cubit)** și **programare asincronă**.
Datele sunt citite din `assets/data/fitness_data.json` (fișierul variantei 3).

## Ce face aplicația

| Cerință | Unde e implementată |
|---|---|
| Date din JSON, încărcate asincron | `AssetFitnessRepository.loadFitnessData()` (`rootBundle.loadString` + `jsonDecode`, cu o întârziere de 800 ms ca să se vadă Loading) |
| Modelare date | `lib/data/models/` — câte o clasă pentru fiecare parte din JSON, cu `fromJson` |
| Stări Loading / Success / Empty / Error | `HomeStatus` în `home_state.dart`; afișate în `HomeScreen` cu `LoadingView` și `MessageView` |
| Căutare | câmpul „Search workouts” → `HomeCubit.search()` |
| Filtrare | chip-urile All Type / Pilates / Cardio / Boxing / Yoga → `HomeCubit.selectFilter()` |
| Sortare | butonul ⇅ → Recommended, Name (A-Z), Calories, Duration → `HomeCubit.changeSort()` |
| Favorite | inimioara de pe card / din detalii → `HomeCubit.toggleFavorite()`; butonul ♥ de lângă căutare → doar favorite |
| Pagina de detalii | tap pe un program → `ProgramDetailsScreen`; „Start Now” sau „Available at” → `GymDetailsScreen` |

Notă: în JSON programele nu au câmp de categorie, așa că se deduce din titlu
(„Yoga” → yoga, „Cardio Training” → cardio). „Pilates” și „Boxing” nu au
programe, deci afișează starea **Empty** cu butonul „Clear filters”.

## Structura proiectului

```
lib/
├── main.dart                     # BlocProvider<HomeCubit> deasupra MaterialApp
├── core/theme/app_theme.dart     # culori și stiluri de text (din Figma)
├── data/
│   ├── models/                   # HomeHeader, DailyChallenge, FeaturedPlan,
│   │                             # WorkoutFilter, WorkoutProgram, Gym, FitnessData
│   └── repositories/
│       └── fitness_repository.dart   # încărcarea asincronă a JSON-ului
├── logic/home/
│   ├── home_cubit.dart           # logica: load, search, filter, sort, favorite
│   └── home_state.dart           # starea + lista filtrată/sortată (visiblePrograms)
└── presentation/
    ├── screens/                  # HomeScreen, ProgramDetailsScreen, GymDetailsScreen
    └── widgets/                  # componente UI reutilizabile (carduri, chip-uri,
                                  # butoane, LoadingView, MessageView, ...)
```

## Fluxul datelor

```
JSON (assets) ──async──▶ FitnessRepository ──▶ HomeCubit ──emit(HomeState)──▶ BlocBuilder ──▶ UI
                                                  ▲                                         │
                                                  └──────── search / filter / sort / ♥ ─────┘
```

## Rulare

```bash
flutter pub get
flutter run
flutter test
```

Pachete: `flutter_bloc`, `equatable`, `google_fonts`; pentru teste `bloc_test`.
Pozele sunt încărcate din URL-urile din JSON (e nevoie de internet; fără
internet apare un fundal gri în locul lor).
