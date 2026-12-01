# Laborator nr. 4 — Fitness App (REST API + JSON + Clean Architecture)

Aplicația din laboratorul 3 (același design), dar datele nu mai vin dintr-un
fișier JSON local, ci de la un serviciu Web REST prin HTTP:

| Endpoint | Ce conține | Unde e folosit |
|---|---|---|
| `GET https://test-api-jlbn.onrender.com/lab2026/v3/feed` | header, challenge, featured plans, filtre, programe | ecranul Home + detalii program |
| `GET https://test-api-jlbn.onrender.com/lab2026/v3/feed/details` | sala de sport, facilități, preț, buton Reserve | detalii sală + „Available at” |

## Clean Architecture — straturile

```
lib/
├── main.dart                          # configureDependencies() + MultiBlocProvider
├── core/                              # cod comun, folosit de toate straturile
│   ├── constants/api_constants.dart   # baseUrl, endpoint-uri, timeout
│   ├── di/injection.dart              # get_it: leagă straturile între ele
│   ├── error/exceptions.dart          # excepții tehnice (stratul Data)
│   ├── error/failures.dart            # erori cu mesaj pentru UI (Domain)
│   ├── network/api_client.dart        # http GET + status code + jsonDecode
│   ├── result/result.dart             # sealed Result<T>: Success | Failed
│   ├── theme/app_theme.dart           # culori și text (Figma)
│   └── usecase/usecase.dart           # interfața UseCase<T>
│
├── domain/                            # logica aplicației — Dart pur, fără Flutter/HTTP/JSON
│   ├── entities/                      # HomeFeed, HomeHeader, DailyChallenge, FeaturedPlan,
│   │                                  # WorkoutFilter, WorkoutProgram, Gym, Amenity
│   ├── repositories/fitness_repository.dart   # contract (abstract)
│   └── usecases/                      # GetHomeFeed, GetGymDetails
│
├── data/                              # de unde vin datele
│   ├── datasources/fitness_remote_data_source.dart   # apelează API-ul
│   ├── models/                        # DTO-uri cu @JsonSerializable + toEntity()
│   │   ├── home_feed_model.dart (+ .g.dart generat)
│   │   └── gym_details_model.dart (+ .g.dart generat)
│   └── repositories/fitness_repository_impl.dart     # Model -> Entity, Exception -> Failure
│
└── presentation/                      # UI + state management (Cubit)
    ├── cubits/home/                   # HomeCubit + HomeState (load, refresh, search, filter, sort, ♥)
    ├── cubits/gym/                    # GymCubit + GymState (detaliile sălii)
    ├── screens/                       # HomeScreen, ProgramDetailsScreen, GymDetailsScreen
    └── widgets/                       # componente reutilizabile (carduri, chip-uri, butoane,
                                       # LoadingView, MessageView, ...)
```

Regula dependențelor: **Presentation → Domain ← Data**. Domain nu importă nimic
din Data sau Presentation; Data implementează interfața din Domain.

## Fluxul datelor (UI → Web Service → UI)

```
 HomeScreen ──(la pornire / Try again / pull-to-refresh)──▶ HomeCubit.load()
                                                               │ emit(Loading)
                                                               ▼
                                                     GetHomeFeed()  (use case)
                                                               ▼
                                              FitnessRepository (interfață Domain)
                                                               ▼
                                              FitnessRepositoryImpl (Data)
                                                               ▼
                                         FitnessRemoteDataSource.getHomeFeed()
                                                               ▼
                                         ApiClient.getJson('/feed')  ── HTTP GET ──▶  REST API
                                                                     ◀── 200 + JSON ──
                                              jsonDecode  →  Map<String, dynamic>
                                              HomeFeedModel.fromJson(map)   (deserializare)
                                              model.toEntity()  →  HomeFeed
                                              Success(HomeFeed)  sau  Failed(Failure)
                                                               ▼
                         HomeCubit: emit(Success / Empty / Error)
                                                               ▼
                         BlocBuilder reconstruiește UI-ul (carduri, grilă, mesaj de eroare)
```

Pentru sală e același drum, cu `GymCubit` → `GetGymDetails` → `/feed/details`.
`GymCubit` cere datele abia când e deschis un ecran care are nevoie de ele și
le păstrează (a doua deschidere nu mai face cerere).

## Operații asincrone, loading și erori

- toate cererile sunt `async`/`await`, cu timeout de 60 s (serverul de pe
  Render „adoarme” și prima cerere poate dura mai mult);
- stări: **Loading** (`LoadingView`), **Success**, **Empty**, **Error**
  (`MessageView.error` cu buton „Try again”);
- pull-to-refresh pe Home: datele vechi rămân pe ecran; dacă refresh-ul eșuează
  apare un SnackBar cu eroarea;
- erorile sunt traduse în mesaje clare:

| Ce se întâmplă | Excepție (Data) | Failure (Domain) |
|---|---|---|
| fără internet / DNS | `NetworkException` | `NetworkFailure` |
| serverul nu răspunde la timp | `RequestTimeoutException` | `TimeoutFailure` |
| status code ≠ 2xx | `ServerException(code)` | `ServerFailure(code)` |
| corp invalid / structură greșită | `ParsingException` | `ParsingFailure` |

## JSON Serialization

Modelele din `data/models` folosesc `json_annotation` + `json_serializable`.
`fromJson` / `toJson` sunt generate în fișierele `*.g.dart`
(`explicit_to_json` e activat în `build.yaml`, deci și obiectele imbricate
se serializează). Câmpurile lipsă primesc valori implicite prin
`@JsonKey(defaultValue: ...)`. După orice modificare a unui model:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Rulare

```bash
flutter pub get
flutter run          # pe emulator / telefon Android
flutter test         # 23 de teste
```

Teste (`test/`):
- `data/models_test.dart` — parsarea răspunsurilor reale (salvate în `test/fixtures`), round trip toJson/fromJson, valori implicite;
- `data/repository_test.dart` — lanțul ApiClient → DataSource → Repository cu `MockClient` (succes, 500, fără internet, timeout, JSON invalid);
- `presentation/cubits_test.dart` — stările HomeCubit și GymCubit;
- `widget_test.dart` — Loading → Success → detalii program → detalii sală; Error → Try again.

Notă: pe **web** (Chrome) API-ul e blocat de browser, fiindcă serverul nu trimite
header-e CORS; aplicația afișează starea de eroare. Pe Android / iOS / desktop
nu există această restricție. URL-ul de bază se poate schimba la build cu
`--dart-define=API_BASE_URL=...`.

Pachete: `http`, `json_annotation`, `flutter_bloc`, `equatable`, `get_it`,
`google_fonts`; dev: `json_serializable`, `build_runner`, `bloc_test`.
