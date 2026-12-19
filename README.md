# SmartFace – AI Facial Recognition Attendance System

A local-first educational attendance application using React/Vite, FastAPI, OpenCV, `face_recognition`/dlib and SQLite.

## Important source note
This project was assembled from the detailed SmartFace requirements text supplied in the chat. The separate Trainlyze official instruction PDF was not included in the uploaded material, so PDF-specific requirements could not be independently checked.

## Features
- Administrator sign-in with PBKDF2 password hashing and signed JWT sessions.
- Register people and upload multiple face samples.
- Actual dlib/face_recognition 128-dimensional face embeddings; no hardcoded or simulated identities.
- Browser webcam preview; frames are sent to the local FastAPI service for face matching.
- Green/known and red/unknown result labels; unknown faces are never enrolled.
- Automatic daily duplicate-safe attendance in SQLite.
- Dashboard counts, weekly/monthly charts, people directory, attendance filters and CSV export.
- Local face-image storage and delete workflow.
- Light/dark theme and responsive layout.

## Requirements
- Windows 11 (64-bit)
- Python 3.10 x64 recommended for the legacy `face_recognition`/dlib stack.
- Node.js 20 LTS or newer (npm included).
- Microsoft C++ Build Tools with the C++ workload and CMake may be required if pip cannot find a compatible dlib wheel.
- Webcam and a modern browser.

### Windows dlib compatibility
`face_recognition` depends on dlib. Windows wheel availability varies by Python version and machine. This project pins dlib 19.24.6 and NumPy 1.26.4, but pip may need to compile dlib locally. Install Visual Studio Build Tools (Desktop development with C++) and CMake, then retry `install.bat`. Do not ignore a failed dlib install: real recognition cannot run without it. Python 3.10 x64 is the recommended environment for this educational stack. A successful installation on every Windows configuration cannot be guaranteed.

## Quick start
1. Install Python 3.10 x64 and check **Add Python to PATH**.
2. Install Node.js LTS and check `node -v` and `npm -v`.
3. Extract the ZIP to a writable folder (avoid `Program Files`).
4. Double-click `install.bat` and wait for all steps to finish.
5. Open `backend\.env` and change `SECRET_KEY`, `ADMIN_USERNAME` and `ADMIN_PASSWORD`.
6. Run `start.bat`.
7. Open http://127.0.0.1:5173 in your browser.
8. Sign in using the username/password configured in `backend\.env`.

Default first-run login if you do not change the environment file: `admin` / `ChangeMe123!`. Change it before real use.

## Face registration
1. Select **Register Person** and enter a unique person ID and name.
2. Create the profile.
3. Upload several clear, front-facing JPG/PNG/WEBP photos with good lighting. Each photo must contain exactly one face.
4. Select **Process face images**. Images without exactly one detectable face are skipped.
5. The profile appears as Face Ready in People when at least one embedding was saved.

Consent must be obtained before collecting biometric data. Do not register a person without their informed consent.

## Live attendance
1. Select **Live Recognition**, then **Start camera**.
2. Allow browser camera access.
3. The browser captures a frame about once per second and posts it to the local backend.
4. The backend compares the detected face against stored embeddings. A known match gets one attendance entry for the current calendar date. Further matches that day show “Already marked today”.
5. Unknown people are shown as Unknown and are never automatically registered.
6. Select **Stop camera** when finished.

The application processes frames locally on your computer. Camera access requires localhost or HTTPS in supported browsers. Live webcam behavior must be checked on the target laptop; it has not been validated against every webcam/driver.

## Attendance and CSV
- Attendance page supports person search and date filter.
- Export CSV downloads all attendance rows.
- The CSV is also maintained at `attendance/attendance.csv`.
- SQLite database is created at `backend/data/smartface.db`.

## Architecture
Browser (React/Vite) → REST API (FastAPI/Uvicorn) → face_recognition/dlib + OpenCV → SQLite and local image folders. The browser sends JPEG frames; the backend performs face detection, embedding extraction, Euclidean distance comparison and attendance insertion.

## Recognition concepts
- **HOG feature extraction:** Histogram of Oriented Gradients describes local image gradient patterns. The `face_recognition` HOG detector is a CPU-friendly face detector; it is not the identity embedding itself.
- **dlib deep metric learning:** A trained neural network maps a face crop to a compact feature vector so images of the same person tend to be closer than images of different people.
- **128-dimensional embedding:** `face_recognition.face_encodings` returns a 128-number vector representing facial features.
- **Euclidean distance:** The backend uses `face_recognition.face_distance` to measure distance between vectors. Smaller distances indicate a closer match. The threshold is configurable in `.env`; lower is stricter. A match is not proof of identity.
- **OpenCV video capture loop:** In this web version, the browser owns the camera stream and periodically captures a frame to a canvas. FastAPI receives the frame and uses OpenCV/Pillow for image preparation. This avoids requiring direct camera access from the server process.
- **CSV attendance logging:** SQLite is the source of truth. After attendance changes, the CSV is rewritten from database rows to keep the export consistent.

## API overview
All endpoints except `/api/health` and `/api/auth/login` require `Authorization: Bearer <token>`.

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/health` | Health check |
| POST | `/api/auth/login` | Admin login |
| GET | `/api/dashboard` | Statistics and chart data |
| GET/POST | `/api/people` | List/create people |
| PUT/DELETE | `/api/people/{id}` | Update/delete person |
| POST | `/api/people/{id}/faces` | Upload face samples |
| POST | `/api/recognize` | Recognize an uploaded frame and mark attendance |
| GET | `/api/attendance` | Search/filter attendance |
| GET | `/api/attendance/export` | Download CSV |
| GET | `/api/settings` | Read configuration |
| GET | `/api/about` | Project information |

Interactive API documentation: http://127.0.0.1:8000/docs

## Troubleshooting
- **Python not found:** reinstall Python x64 and enable Add Python to PATH.
- **Node/npm not found:** install Node.js LTS and reopen Command Prompt.
- **dlib build error:** install Visual Studio C++ Build Tools (C++ workload) and CMake; use Python 3.10 x64; rerun `install.bat`.
- **NumPy/OpenCV import errors:** ensure the virtual environment is active and reinstall the pinned requirements.
- **Camera permission denied:** allow camera permission for `http://127.0.0.1:5173`; close other apps using the webcam.
- **No faces accepted:** use clear, well-lit, front-facing photos with exactly one face.
- **401 responses:** sign out and sign in again; token sessions expire after 12 hours.
- **Port in use:** close the other process using port 8000 or 5173.

## Data privacy and limitations
This is an educational starter application, not a certified biometric access-control system. Facial matching may produce false accepts and false rejects, and lighting, camera quality, pose and demographic performance can affect results. Use informed consent, restrict access to the machine and data folders, establish retention/deletion rules, and provide a manual alternative. Do not use it as the sole basis for high-impact decisions. There is no liveness/anti-spoofing check.

## GitHub publishing
Create a private repository if the data contains any personal information. Do not commit `.env`, SQLite databases, face images, CSV records, virtual environments or `node_modules`. Review `.gitignore`, then use `git init`, `git add .`, `git commit -m "Initial SmartFace project"` and push to your repository.

## Verification status
The package includes source code and setup scripts. A Windows webcam, dlib compilation, and end-to-end browser test cannot be executed in this build environment. The installation script reports failures rather than silently treating them as successful. Follow the local verification checklist in `TESTING.md`.
