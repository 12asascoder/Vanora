# Plant Pot (PlantPot)

iOS plant-care app plus the **Plant Pot Doctor API**. Open `PlantPot.xcodeproj` in Xcode. The display name is **Plant Pot**.

Plant detection and diagnosis on the phone run **on-device** with Core ML (`PlantDetector` + `PlantDiseaseClassifier`). The backend is still required for `/health`, recovery/history APIs, daily tasks, and optional PlantNet identify.

The project folder name has a trailing space (`DOCTOR APP FOR PLANTA `). Quote it whenever you `cd`.

```bash
cd "/Users/user12/Documents/Programs/DOCTOR APP FOR PLANTA "
```

---

## What you need

- macOS with Xcode (iOS 27 SDK; the app target is iOS 27)
- Python **3.14** (this machine uses 3.14.3) or 3.11–3.13
- A trained disease checkpoint at `backend/data/models/disease.pt` (gitignored; already present on this Mac)
- Optional: a [Supabase](https://supabase.com) project for signed-in users and SQL tables
- Optional: a [Render](https://render.com) Web Service for the hosted FastAPI API (`render.yaml`)
- Optional: a [PlantNet](https://my.plantnet.org/) API key for `POST /v1/plants/identify`

---

## 1. Backend

### Create the venv (once)

```bash
cd "/Users/user12/Documents/Programs/DOCTOR APP FOR PLANTA /backend"
python3 -m venv .venv
source .venv/bin/activate
```

Use the venv’s Python. `python3` outside the venv is the system interpreter.

### Install packages

```bash
pip install -U pip
pip install -r requirements-app.txt
pip install torch torchvision
```

`requirements-app.txt` is the API stack (FastAPI, uvicorn, Pillow, Pydantic, Supabase, …).  
`torch` is **required** at startup because `app.main` loads `data/models/disease.pt`.

Do **not** pin the old versions `pillow==11.1.0` or `pydantic==2.10.4` on Python 3.14. Those have no 3.14 wheels and fail while compiling from source (Pillow needs JPEG headers; pydantic-core’s PyO3 maxes out at 3.13). The file uses `>=` so pip can take wheels.

`backend/requirements-ml.txt` pins `torch==2.5.1`. Skip that pin on Python 3.14; install current `torch` / `torchvision` instead.

### Environment file

```bash
cp .env.example .env
```

Edit `backend/.env` if you use Supabase or PlantNet. Local anonymous calls work with the defaults:

```
APP_ENV=development
API_HOST=0.0.0.0
API_PORT=8000
ALLOW_ANONYMOUS=true
MODEL_DIR=data/models
```

`backend/.env` is gitignored.

### Disease weights

Startup fails if this file is missing:

```
backend/data/models/disease.pt
```

`backend/data/` is gitignored. On this machine the file is already there (~6.1 MB), with `disease_temperature.json` next to it.

### Start the API

Always start **`app.main`**, not `api.main`. `api.main` is the older standalone doctor server and also binds port 8000.

```bash
cd "/Users/user12/Documents/Programs/DOCTOR APP FOR PLANTA /backend"
source .venv/bin/activate
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

You want:

```
INFO:     Uvicorn running on http://0.0.0.0:8000
INFO:     Application startup complete.
```

### Check it

```bash
curl http://127.0.0.1:8000/
curl http://127.0.0.1:8000/health
```

Expected:

```json
{"service":"plantpot-doctor","docs":"/docs"}
{"status":"ok","service":"plantpot-doctor","model_loaded":true,"model_classes":38}
```

Interactive docs: [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)

### Port 8000 already in use

```
ERROR:    [Errno 48] Address already in use
```

Something is already listening (often an older `uvicorn api.main:app`). Find and stop it:

```bash
lsof -nP -iTCP:8000 -sTCP:LISTEN
kill <PID>
```

Then start `app.main` again. Do not run both servers.

---

## 2. iOS app

### Open and run

1. Open `PlantPot.xcodeproj` (not a folder of Swift files).
2. Scheme: **PlantPot**.
3. Pick an iPhone simulator or a signed-in device.
4. Run (⌘R).

The tab bar is the system one: **Home**, **Garden**, **Doctor**, **Fertiliser**.

### Backend URL

| Where you run the app | API URL |
| --- | --- |
| Simulator | `http://127.0.0.1:8000` (hard-coded; ignore Info.plist) |
| Physical iPhone | `http://<your-Mac-LAN-IP>:8000` in `Info.plist` → `API_BASE_URL` |

Find the Mac IP:

```bash
ipconfig getifaddr en0
```

Put that in `Info.plist` as `API_BASE_URL` and `DOCTOR_API_URL`, for example `http://10.9.73.103:8000`. Phone and Mac must be on the same Wi-Fi. Keep the backend bound to `0.0.0.0`, not `127.0.0.1`.

Release builds require `https` (Render provides this) unless the host is loopback or RFC1918 (`10.`, `192.168.`, `172.`). Debug LAN HTTP is allowed.

### On-device models

Bundled under `PlantPot/Resources/Models/`:

- `PlantDetector.mlmodel`
- `PlantDiseaseClassifier.mlmodel`

Doctor camera detect/diagnose uses these. No network is required for that path. Keep both names; do not leave a second `PlantDetector.mlpackage` next to them or Xcode will collide on the class name.

---

## 3. Host on Render (+ Supabase for data)

**Split:** [Render](https://render.com) runs FastAPI + PyTorch (`app.main`). [Supabase](https://supabase.com) holds Postgres + Auth. Supabase does **not** run this Python API.

### A. Supabase (database / auth)

1. Create a project.
2. In the SQL editor run, in order:
   - `backend/sql/001_init.sql`
   - `backend/sql/002_task_engine.sql`
3. Optional seed upserts:

   ```bash
   cd backend
   source .venv/bin/activate
   python -m app.db.seed
   ```

4. Copy from Supabase → Settings → API:
   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`
   - `SUPABASE_SERVICE_ROLE_KEY`
   - `SUPABASE_JWT_SECRET`
5. Mirror `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `Info.plist` for the iOS client.

With `ALLOW_ANONYMOUS=true`, doctor routes accept requests with no Bearer token (user id `anonymous`). Set it to `false` when you want a real sign-in.

### B. Host `disease.pt` somewhere HTTPS can reach

`backend/data/` is gitignored, so Render’s git build will not include weights. Upload at least:

- `backend/data/models/disease.pt` (~6.1 MB)
- optional: `disease_temperature.json`

Good options: Supabase Storage (public or signed URL), S3, or any static file host. You will paste those URLs into Render as `MODEL_URL` / `MODEL_TEMPERATURE_URL`.

### C. Deploy the API on Render

Repo already has:

- `render.yaml` (Blueprint)
- `backend/Dockerfile`
- `backend/scripts/render_start.sh` (downloads weights, then `uvicorn` on `$PORT`)

**Dashboard path**

1. [Render](https://dashboard.render.com) → **New** → **Blueprint** (or Web Service) → connect this Git repo.
2. Root / Dockerfile context: `backend` (Blueprint sets `rootDir: backend`).
3. Health check path: `/health`
4. Plan: **Starter** or higher (Free often OOMs loading torch).
5. Environment variables:

| Key | Value |
| --- | --- |
| `APP_ENV` | `production` |
| `ALLOW_ANONYMOUS` | `true` until Apple/Supabase auth is live |
| `MODEL_DIR` | `data/models` |
| `MODEL_URL` | HTTPS URL to `disease.pt` |
| `MODEL_TEMPERATURE_URL` | optional HTTPS URL to `disease_temperature.json` |
| `SUPABASE_URL` | from Supabase |
| `SUPABASE_ANON_KEY` | from Supabase |
| `SUPABASE_SERVICE_ROLE_KEY` | from Supabase |
| `SUPABASE_JWT_SECRET` | from Supabase |
| `PLANTNET_API_KEY` | optional |

6. Deploy. Confirm:

```bash
curl https://YOUR-SERVICE.onrender.com/
curl https://YOUR-SERVICE.onrender.com/health
```

Expect `model_loaded: true`.

### D. Point the iOS app at Render

In `Info.plist` set both to the Render HTTPS URL (no trailing slash):

- `API_BASE_URL` → `https://YOUR-SERVICE.onrender.com`
- `DOCTOR_API_URL` → `https://YOUR-SERVICE.onrender.com`

Simulator still uses `http://127.0.0.1:8000` unless you change `PlantPotConfig`. Physical devices need the Render `https` URL (LAN IP is only for local uvicorn).

---

## 4. Optional: retrain and export Core ML

Needs a machine that can run PyTorch training (GPU or Apple Silicon). Datasets land in `backend/data/` (gitignored).

**PlantNet-300K** (species ID for `PlantDetector`) has three Zenodo versions (~105 GB of zips). You need well over that free for download + unpack. Prefer downloading one large archive at a time if disk is tight.

```bash
cd "/Users/user12/Documents/Programs/DOCTOR APP FOR PLANTA /backend"
source .venv/bin/activate
pip install torch torchvision coremltools

# Disease (PlantVillage) + all PlantNet-300K versions (v1.0, v1.1, v2.0)
python training/download.py plantvillage plantnet-all
python training/prepare.py
python training/train_disease.py --epochs 5
python training/train_species.py --version v2.0 --epochs 3
python training/export_coreml.py
```

`export_coreml.py` writes:
- `PlantDetector.mlmodel` from `data/models/species.pt` (PlantNet species)
- `PlantDiseaseClassifier.mlmodel` from `data/models/disease.pt` (PlantVillage)

Rebuild the iOS app after export. Downloads resume with `curl -C -` if interrupted.

---

## API map (`app.main`)

| Method | Path | Notes |
| --- | --- | --- |
| GET | `/` | Service name + docs link |
| GET | `/health` | Model loaded + class count |
| POST | `/v1/doctor/detect` | Upload a plant photo |
| POST | `/v1/doctor/diagnose` | Photo + optional notes / plant_id |
| POST | `/v1/doctor/recovery` | Start a recovery plan |
| GET | `/v1/doctor/recovery/{plan_id}` | |
| POST | `/v1/doctor/recovery/{plan_id}/tasks/{task_id}/complete` | |
| POST | `/v1/doctor/recovery/{plan_id}/checkin` | Follow-up photo |
| GET | `/v1/doctor/history` | |
| POST | `/v1/plants/identify` | PlantNet if `PLANTNET_API_KEY` is set |
| POST | `/tasks/generate` | Daily task engine |
| GET | `/tasks/today` | |
| POST | `/tasks/{task_id}/complete` | |
| POST | `/tasks/{task_id}/snooze` | |

---

## Troubleshooting

**`Failed building wheel for pillow` / jpeg headers**  
Python 3.14 tried to compile old Pillow from source. Use current `requirements-app.txt` (`pillow>=11.2.0`) so pip gets a wheel. Do not install `pillow==11.1.0`.

**`Failed building wheel for pydantic-core` / PyO3 maximum 3.13**  
Same cause: `pydantic==2.10.4` has no 3.14 wheel. Use `pydantic>=2.11.0`.

**`disease weights missing` / `torch is required to load disease.pt`**  
Put `disease.pt` in `backend/data/models/` and `pip install torch torchvision` inside `.venv`.

**`Address already in use`**  
Kill the process on 8000 (`lsof` + `kill`) and start `app.main` only.

**Simulator talks to the API, phone does not**  
Simulator uses `127.0.0.1`. A phone on the same Wi‑Fi needs the Mac LAN IP in `Info.plist` and uvicorn on `0.0.0.0`. For production, set `API_BASE_URL` to the Render `https://…onrender.com` URL.

**Render deploy: `disease.pt missing`**  
Set `MODEL_URL` to an HTTPS link for `disease.pt` (file is gitignored). Optional `MODEL_TEMPERATURE_URL` for `disease_temperature.json`.

**Render deploy: OOM / killed while loading torch**  
Bump off the Free plan; Starter (or higher) is the practical minimum for this image.

**`PlantPot.xcodeproj` does not exist**  
You are inside `backend/`. `cd` one directory up (quoted path) and open the project from there.
