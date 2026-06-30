# AgriSense (SIH-25044) - Smart Agriculture Management System

AgriSense is an AI-powered smart agricultural management platform designed to empower farmers with localized yield predictions, weather insights, soil analysis, and offline-capable synchronization. Built using a robust Python (FastAPI) backend, a high-performance Flutter mobile frontend, and an XGBoost-based Machine Learning prediction model trained on over five decades of agricultural statistics from Odisha.

---

## 📁 Repository Structure

The workspace is organized into two main sub-projects and documentation resources:

```
sihfinal/
│
├── SIH25044_B/                      # Backend Server & Machine Learning Models
│   ├── backend/                     # FastAPI Application
│   │   ├── app/                     # Main source code (API, Core, DB, Models, Services, Schemas)
│   │   ├── tests/                   # Backend tests (full flow validation)
│   │   ├── Dockerfile & docker-compose.yml
│   │   └── requirements.txt         # Backend Python dependencies
│   ├── 01_modelMaking/              # Jupyter Notebooks, Dataset, & Trained Models
│   │   ├── 01_modelMaking.ipynb     # XGBoost Model training notebook
│   │   ├── 02_modelTestin.ipynb     # Model validation & evaluation
│   │   ├── final_dataset.csv        # Historical Odisha agricultural dataset
│   │   └── xgboost_crop_yield_model_*.pkl
│   └── myenv/                       # Backend virtual environment
│
├── SIH-25044_AlgoZenithX-main/      # Mobile Application (Frontend)
│   ├── lib/                         # Flutter Dart source code (screens, services, providers)
│   ├── pubspec.yaml                 # Frontend dependencies (fl_chart, flutter_map, provider, etc.)
│   └── README.md                    # Frontend-specific documentation
│
├── INTEGRATION_COMPLETE.md          # Full End-to-End integration summary
└── README.md                        # Project root documentation (this file)
```

---

## 🎯 Key Features

1. **AI Yield Prediction**: Leverages an XGBoost regressor model trained on five decades of historical crop statistics from Odisha to predict crop yields (tons/ha & total tons) based on soil NPK levels, farm size, location (district), crop selection, and seasonal average rainfall/temperature.
2. **Dynamic Soil & NPK Diagnostics**: Gauge indicators show Nitrogen (N), Phosphorus (P), and Potassium (K) levels, warning users if values are out of ideal bounds and providing actionable fertilizer suggestions.
3. **OpenWeatherMap & Open-Meteo Integration**: Fetches real-time weather, 10-day forecasts, and historical seasonal averages for all 30 districts of Odisha.
4. **Agromonitoring API**: Integrates satellite and agromonitoring data to track soil parameters.
5. **Offline Sync Capability**: Mobile application saves agricultural records, configuration options, and yield prediction histories locally using an SQLite database and queues sync requests to push/pull updates when connection is restored.
6. **Multi-language Localization**: Fully supports English, Hindi (हिंदी), and Odia (ଓଡ଼ିଆ) translations for farm configurations, notifications, recommendations, and dashboards.
7. **Role-Based Access Control**: Simple configuration for both Farmers (personal dashboard) and Agricultural Officials (admin view with regional aggregate stats).

---

## 🛠️ Tech Stack

### Backend
- **Framework**: FastAPI (Asynchronous REST API)
- **Database**: PostgreSQL with PostGIS extension (for spatial/geospatial farm boundaries)
- **ORM**: SQLAlchemy (with GeoAlchemy2 for geospatial queries)
- **Authentication**: JWT (JSON Web Tokens) with python-jose & passlib
- **Testing**: pytest & pytest-asyncio
- **HTTP Clients**: httpx

### Mobile Frontend
- **Framework**: Flutter (Dart)
- **State Management**: Provider
- **Local Storage**: Sqflite (SQLite helper) & SharedPreferences
- **UI Components**: fl_chart (for yield graphs), flutter_map (with latlong2 for geospatial visualization), google_fonts, and flutter_animate
- **Voice input**: speech_to_text (for accessibility in regional languages)

### Machine Learning
- **Algorithm**: XGBoost Regressor
- **Frameworks**: scikit-learn, xgboost, pandas, numpy, joblib
- **Training Data**: Historical Odisha Agricultural Dataset (from 01_modelMaking)

---

## 🚀 Installation & Setup

### Prerequisites
- **Python 3.11+** installed
- **Flutter SDK** installed and configured
- **PostgreSQL 15+** with the **PostGIS** extension enabled
- API Keys for:
  - **OpenWeatherMap** (from [openweathermap.org](https://openweathermap.org/api))
  - **Agromonitoring** (from [agromonitoring.com](https://agromonitoring.com/api))

---

### 1. Database Setup

1. Create a PostgreSQL database called `sihdb` (or matching your `.env` settings).
2. Enable the PostGIS extension in the database:
   ```sql
   CREATE DATABASE sihdb;
   \c sihdb
   CREATE EXTENSION postgis;
   ```
3. If there is a schema mismatch from older versions, you can wipe the tables by running the provided database correction script inside the backend folder:
   ```bash
   cd SIH25044_B/backend
   ..\myenv\Scripts\python fix_db.py
   ```
   *Note: This script drops all tables safely (CASCADE) to allow SQLAlchemy to recreate them with the correct columns on backend startup.*

---

### 2. Backend Configuration & Execution

1. Navigate to the backend directory:
   ```bash
   cd SIH25044_B/backend
   ```
2. Create or verify the `.env` file containing configuration variables:
   ```env
   POSTGRES_USER=postgres
   POSTGRES_PASSWORD=your_postgres_password
   POSTGRES_DB=sihdb
   POSTGRES_HOST=localhost
   POSTGRES_PORT=5432
   DATABASE_URL=postgresql+psycopg2://postgres:your_postgres_password@localhost:5432/sihdb
   SECRET_KEY=supersecretkeychangeme
   ALGORITHM=HS256
   ACCESS_TOKEN_EXPIRE_MINUTES=60
   OPENWEATHER_API_KEY=YOUR_OPENWEATHER_API_KEY
   AGROMONITORING_API_KEY=YOUR_AGROMONITORING_API_KEY
   WEATHER_UPDATE_INTERVAL_HOURS=6
   ```
3. Run Python unit & integration tests to verify your database connection and code health:
   ```bash
   ..\myenv\Scripts\pytest
   ```
4. Start the FastAPI development server:
   ```bash
   ..\myenv\Scripts\uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
   ```
5. Interactive Swagger documentation will be available at [http://localhost:8000/docs](http://localhost:8000/docs).

---

### 3. Frontend Mobile Application Setup

1. Navigate to the frontend directory:
   ```bash
   cd SIH-25044_AlgoZenithX-main
   ```
2. Fetch Flutter packages:
   ```bash
   flutter pub get
   ```
3. Update the API Base URL in `lib/services/api_service.dart` if testing on a physical mobile device. Change the base URL to your computer's local network IP or your active `ngrok` endpoint:
   ```dart
   static String get _baseUrl {
     if (kIsWeb) {
       return 'http://127.0.0.1:8000/api/v1';
     }
     // Update with your ngrok free domain or Wi-Fi local network IP
     return 'https://unnodding-arlena-covenantal.ngrok-free.dev/api/v1';
   }
   ```
4. Run code analysis to verify the state of the codebase:
   ```bash
   flutter analyze
   ```
5. Launch the application:
   ```bash
   flutter run
   ```

---

## 📊 Machine Learning Model Details

The ML yield prediction is located under `SIH25044_B/01_modelMaking/` and uses `xgboost_crop_yield_model_*.pkl`.
During prediction, the model takes:
- **Location**: Categorical encoding of 30 Odisha districts (encoded with a LabelEncoder).
- **Crop**: Normalized crop names (e.g., moong, groundnut, rice, wheat).
- **NPK values**: Soil macronutrients (N, P, K in kg/ha).
- **Seasonal Climate**: Seasonal average temperature (°C) and seasonal total rainfall (mm) retrieved dynamically from weather services based on the district and season.
- **Land Area**: Area converted to hectares.

---

## ✅ Integration Checklist Status

All core modules are verified and fully complete:
- [x] **Geospatial & Farms**: GeoJSON polygon validation and registration are functional.
- [x] **XGBoost Inference**: FastAPI predictor service loads XGBoost parameters and preprocessing objects to compute yield predictions dynamically.
- [x] **Localization**: Odia, Hindi, and English dictionaries are integrated on both frontend and backend.
- [x] **Automatic Weather Job**: Asynchronous periodic weather background loops run every 6 hours to keep forecast logs fresh.
- [x] **Offline Synchronization**: The Flutter app records state changes in SQLite and pushes queued logs when internet accessibility resumes.
