# Inclusive Job Ecosystem — Functional Prototype (Mock Services)

**Stack (ตามที่เลือก):**
- ผู้ใช้พิการ (Mobile): **Flutter (Dart 3.x)** — Voice/ScreenReader/Training Mode (PoC)
- บริษัท/แอดมิน (Web): **Next.js 14 (React 18 + TS)** — Jobs, Quality, CSR
- Backend กลาง: **NestJS (Node 20)** — match/jobs/wallet/auth (mock)
- Workers: **Python 3.11 + FastAPI** — ASR/Quality/NLP (mock)

> โค้ดนี้เป็น **prototype พร้อมทดสอบ** กับผู้ใช้กลุ่มเล็ก โดยใช้ **mock service** ทั้งหมดก่อนเชื่อมระบบจริง

## Quick Start

### 1) Backend (NestJS, Mock APIs)
```bash
cd apps/backend_api
npm i
npm run start:dev
# API base: http://localhost:3001
```

### 2) Admin Dashboard (Next.js 14)
```bash
cd apps/admin_dashboard
npm i
npm run dev
# Web: http://localhost:3000
# ตั้ง ENV NEXT_PUBLIC_API_BASE=http://localhost:3001 (ถ้าจำเป็น)
```

### 3) Python Worker (ASR/Quality mock)
```bash
cd apps/worker_py
pip install -r requirements.txt
uvicorn app:app --reload --port 8011
# Base: http://localhost:8011
```

### 4) Flutter App (User)
- สร้างโปรเจกต์ Flutter ใหม่ (เฉพาะครั้งแรก): `flutter create user_flutter`
- นำไฟล์ในโฟลเดอร์นี้ไปวางทับใน `apps/user_flutter/` หรือคัดลอก `lib/` และ `pubspec.yaml` ไปแทน
```bash
cd apps/user_flutter
flutter pub get
flutter run
```
> ค่าเริ่มต้น API ของแอปมือถือ: `http://10.0.2.2:3001` (Android emulator). ถ้าใช้อุปกรณ์จริงในเครือข่ายเดียวกัน เปลี่ยนเป็น IP เครื่อง dev

## ฟีเจอร์ที่ครอบคลุม
- Voice/NLP (mock): ปุ่มพูด “อยากทำงานวันนี้ 1 ชั่วโมง” → แนะนำ micro jobs
- Training Mode: overlay step-by-step สอนใช้งาน
- Inclusive Matching: skill + healthToday + availability (heuristic) จาก mock data
- Quality Check + Auto Payout (mock)
- Admin: โพสต์งาน, ดูงานที่ส่ง, ดูคะแนนคุณภาพ, ออกรายงาน CSR (mock JSON)

## โครงสร้าง
```
prototype_inclusive_job/
  apps/
    backend_api/       # NestJS mock API
    admin_dashboard/   # Next.js 14 App Router
    worker_py/         # FastAPI mock worker
    user_flutter/      # Flutter app sources (lib/ + pubspec.yaml)
```
