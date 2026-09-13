# Akuntansi Lokal - Sistem Akuntansi untuk UKM Indonesia

Sistem akuntansi berbasis web untuk Usaha Kecil Menengah (UKM) di Indonesia, 
mengikuti standar SAK EMKM / PSAK dengan basis accrual.

## 🚀 Fitur Utama

- **Double-entry accounting** dengan jurnal immutable
- **Multi-tenant ready** (company_id di semua tabel)
- **SAK EMKM compliant** - Chart of Accounts sesuai standar
- **PPN & PPh** support dengan perhitungan otomatis
- **Fixed Asset** dengan depresiasi garis lurus
- **Laporan Keuangan**: Neraca, Laba Rugi, Arus Kas, Buku Besar
- **Bahasa Indonesia** dengan i18n ready

## 🛠️ Tech Stack

### Backend
- NestJS 10 + TypeScript
- Prisma ORM + PostgreSQL 16
- Jest + Supertest untuk testing

### Frontend
- Next.js 14 App Router
- TypeScript + Tailwind CSS
- shadcn/ui components
- TanStack Query + Zustand

### DevOps
- Docker Compose (PostgreSQL + PgAdmin)
- pino logger

## 📦 Instalasi

### Prerequisites
- Node.js 20+
- Docker & Docker Compose
- Git

### 1. Clone Repository
```bash
git clone https://github.com/hari666unawan-coder/akuntansi-lokal.git
cd akuntansi-lokal
```

### 2. Setup Database dengan Docker
```bash
docker compose up -d postgres pgadmin
```

Tunggu hingga PostgreSQL siap (sekitar 30 detik).

### 3. Install Dependencies Backend
```bash
cd backend
npm install
```

### 4. Setup Database Schema
```bash
# Jalankan migrasi
npx prisma migrate dev

# Seed data awal
npx prisma db seed
```

### 5. Jalankan Backend
```bash
npm run start:dev
```

Backend akan berjalan di `http://localhost:3001`

### 6. Install Dependencies Frontend
```bash
cd ../frontend
npm install
```

### 7. Jalankan Frontend
```bash
npm run dev
```

Frontend akan berjalan di `http://localhost:3000`

## 🔑 Default Credentials

- **Email**: admin@local.dev
- **Password**: admin123

## 📁 Struktur Folder

```
akuntansi-lokal/
├── docker-compose.yml      # Docker configuration
├── .env                    # Environment variables
├── README.md               # Dokumentasi ini
├── docs/                   # Dokumentasi teknis
│   ├── schema.md           # Database schema
│   ├── decisions.md        # Keputusan arsitektur
│   └── roadmap.md          # Roadmap pengembangan
├── backend/                # NestJS backend
│   ├── prisma/
│   │   ├── schema.prisma   # Prisma schema
│   │   └── seed.ts         # Seed data
│   └── src/
└── frontend/               # Next.js frontend
    ├── app/
    └── components/
```

## 🧪 Testing

### Backend Tests
```bash
cd backend
npm run test
```

### E2E Tests
```bash
cd frontend
npm run test:e2e
```

## 📊 Akses PgAdmin

PgAdmin tersedia di `http://localhost:5050`

- **Email**: admin@local.dev
- **Password**: admin123

Server PostgreSQL sudah terkonfigurasi otomatis dengan:
- Host: postgres (dalam Docker network)
- Port: 5432
- Database: akuntansi_db
- User: akuntansi_user
- Password: akuntansi_pass

## 🔐 Keamanan

⚠️ **PENTING**: File `.env` berisi kredensial development. Jangan commit ke production!

Untuk production:
1. Ganti semua password default
2. Gunakan JWT_SECRET yang kuat
3. Enable HTTPS
4. Batasi akses database

## 📝 Lisensi

Open Source - MIT License

## 👥 Kontribusi

Silakan buat issue atau pull request untuk kontribusi.

## 📞 Support

Untuk pertanyaan atau dukungan, buat issue di GitHub repository.
