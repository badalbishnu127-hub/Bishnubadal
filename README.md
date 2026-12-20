# DS ML Lab — Data Science + Machine Learning App

Eutai Flutter code bata **iPhone, Android, Web, Windows, Mac, Linux** — sabai ma chalchha.

## App ma k chha
| Tab | Kaam |
|---|---|
| Data | Sample data, CSV paste, CSV link (Google Sheets pani) |
| Clean | Khali value bharne/hataune, duplicate hataune, Undo |
| EDA | Histogram, scatter, correlation |
| Model | Linear/Logistic Regression, Decision Tree, KNN, K-Means, cloud Random Forest; accuracy, R², confusion matrix, feature importance, overfitting warning, predict |
| Sikne | 6 step, 10 problem + solution, hook, presentation story, chahine skill/tool, bhavishya |
| Settings | Cloud AI server URL, bhasa (Nepali/English) |

Sabai ML phone mai offline chalchha (pure Dart, kunai server chahindaina).

## App kasari paune (sabai bhanda sajilo)
1. Yo code `ds-ml-lab` branch ma push garnus.
2. GitHub Actions aafai chalchha (~15 minute) ra banauchha:
   - **Android APK** → repo ko *Releases → ds-ml-lab-latest* bata phone ma download/install
   - **iPhone** unsigned IPA → Sideloadly/AltStore (free Apple ID) le install, wa App Store/TestFlight ko lagi Apple Developer account ($99/barsa)
   - **Web app** zip → Netlify/Firebase Hosting ma rakhera iPhone Safari ma *Share → Add to Home Screen*
   - **Windows / Mac / Linux** zip

## Aafno computer ma chalaune
```
flutter create --org com.littlemagicstory --project-name ds_ml_lab .
flutter pub get
flutter run            # phone/emulator
flutter build apk      # Android
```

## Bhavishya ko lagi kasari banaiyeko (future-ready)
- **Naya algorithm**: `lib/core/ml/algorithms.dart` ma class, `registry.dart` ma 1 line → UI aafai dekhauchha.
- **Cloud AI**: `backend/` (FastAPI) — Random Forest, Gradient Boosting, bhavishya ma XGBoost/Deep Learning; `/explain` ma LLM le Nepali ma result bujhauchha. Docker le Render/Railway/Cloud Run ma deploy.
- **Naya data source**: `lib/core/remote/backend.dart` (API, Firebase thapna sajilo).
- **Bhasa**: `state.tr('Nepali', 'English')` — naya bhasa thapna `Lang` enum.
- **Naya screen size**: phone ma tala menu, tablet/computer ma side menu aafai.
- **Naya platform**: Flutter le naya platform support gare `flutter create --platforms=...` matra.

## Folder
```
lib/
  main.dart              app + navigation
  app_state.dart         state, bhasa
  core/dataset.dart      CSV, sample, cleaning
  core/stats.dart        mean, median, correlation
  core/ml/               model interface, algorithms, registry, trainer
  core/remote/           cloud server + CSV link
  ui/screens/            5 tab + settings
backend/                 FastAPI cloud server
test/                    ML + widget test
.github/workflows/       sabai platform ko auto build
```
