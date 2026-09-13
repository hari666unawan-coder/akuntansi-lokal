# Roadmap Pengembangan - Akuntansi Lokal

## Iterasi 1: Fondasi ✅ (CURRENT)
**Target**: Setup infrastruktur dasar, database schema, dan seed data

### Deliverables
- [x] Docker Compose (PostgreSQL 16 + PgAdmin)
- [x] Backend NestJS + Prisma setup
- [x] Frontend Next.js 14 + Tailwind setup
- [x] Prisma schema lengkap (semua model & enum)
- [x] Migration 1: Schema initialization
- [x] Migration 2: 4 trigger PostgreSQL
- [x] Seed deterministik (COA, customers, vendors, products, transaksi dummy)
- [x] README.md + docs/schema.md

### Verifikasi
- [ ] docker compose up -d sukses
- [ ] prisma migrate dev sukses
- [ ] prisma db seed 2x → hasil sama
- [ ] SUM(debit)-SUM(credit) per entry = 0
- [ ] Trigger tolak UPDATE jurnal POSTED

---

## Iterasi 2: Jurnal Inti
**Target**: COA management, JournalEntry CRUD, Post, Reverse, Period closing

### Deliverables
- [ ] Modul accounting dengan repository pattern
- [ ] CRUD Account (COA) dengan validasi hierarki
- [ ] JournalEntry: create, update (DRAFT only), delete (DRAFT only)
- [ ] POST jurnal: validasi periode OPEN, generate nomor urut
- [ ] REVERSE jurnal: buat entry reversal, update status original
- [ ] AccountingPeriod: close (SOFT/HARD), reopen
- [ ] Unit test untuk service layer
- [ ] API documentation (/api/v1/journal-entries)

### Endpoint
```
POST   /journal-entries
PATCH  /journal-entries/:id         (DRAFT only)
DELETE /journal-entries/:id         (DRAFT only)
POST   /journal-entries/:id/post
POST   /journal-entries/:id/reverse
GET    /periods/:year/:month/status
POST   /periods/:year/:month/close
POST   /periods/:year/:month/reopen
```

---

## Iterasi 3: Sales & Purchase
**Target**: Invoice, Bill, Credit Note, Debit Note

### Deliverables
- [ ] Modul sales (Invoice, InvoiceLine)
- [ ] Modul purchase (Bill, BillLine)
- [ ] Perhitungan pajak per baris (include/exclude)
- [ ] Generate nomor dokumen via DocumentSequence
- [ ] POST Invoice/Bill → generate jurnal otomatis
- [ ] Credit Note untuk retur penjualan
- [ ] Debit Note untuk tambahan tagihan
- [ ] Integration test end-to-end

### Endpoint
```
CRUD   /invoices
POST   /invoices/:id/post
POST   /invoices/:id/credit-note
CRUD   /bills
POST   /bills/:id/post
POST   /bills/:id/debit-note
```

---

## Iterasi 4: Payment & Expense
**Target**: Pembayaran customer, pembayaran vendor, expense kas kecil

### Deliverables
- [ ] Modul payment (incoming/outgoing)
- [ ] PaymentAllocation (polymorphic: invoiceId | billId)
- [ ] Auto-update paidAmount dan status Invoice/Bill
- [ ] Modul expense untuk kas kecil
- [ ] Jurnal otomatis untuk payment dan expense
- [ ] Validasi alokasi tidak melebihi outstanding

### Endpoint
```
CRUD   /payments
POST   /payments/:id/allocate
CRUD   /expenses
GET    /customers/:id/outstanding
GET    /vendors/:id/outstanding
```

---

## Iterasi 5: Banking & Fixed Asset
**Target**: Bank reconciliation, fixed asset depreciation

### Deliverables
- [ ] BankAccount management
- [ ] Bank reconciliation (match transaksi internal vs eksternal)
- [ ] FixedAsset CRUD
- [ ] Depresiasi garis lurus otomatis (monthly cron)
- [ ] Jurnal depresiasi otomatis
- [ ] Gain/Loss pada disposal aset

### Endpoint
```
CRUD   /bank-accounts
POST   /bank-accounts/:id/reconcile
CRUD   /fixed-assets
POST   /fixed-assets/:id/depreciate
POST   /fixed-assets/:id/dispose
```

---

## Iterasi 6: Reporting & Dashboard
**Target**: Laporan keuangan lengkap dan dashboard

### Deliverables
- [ ] Trial Balance (Neraca Saldo)
- [ ] General Ledger (Buku Besar)
- [ ] Income Statement (Laba Rugi)
- [ ] Balance Sheet (Neraca)
- [ ] Cash Flow Statement (Arus Kas)
- [ ] AR Aging (Piutang berdasarkan umur)
- [ ] AP Aging (Utang berdasarkan umur)
- [ ] Dashboard dengan KPI utama
- [ ] Export CSV/PDF untuk semua laporan

### Endpoint
```
GET /reports/trial-balance
GET /reports/general-ledger
GET /reports/income-statement
GET /reports/balance-sheet
GET /reports/cash-flow
GET /reports/ar-aging
GET /reports/ap-aging
GET /dashboard/summary
```

---

## Iterasi 7: Polish & Production Ready
**Target**: Import CSV, i18n, audit UI, E2E test, dokumentasi lengkap

### Deliverables
- [ ] Import CSV untuk COA, Customer, Vendor, Product
- [ ] Template CSV download
- [ ] i18n setup (Indonesia ↔ English)
- [ ] AuditLog viewer di UI
- [ ] E2E test dengan Playwright
- [ ] Performance optimization (index, query tuning)
- [ ] Security hardening (rate limiting, CORS, helmet)
- [ ] Production deployment guide
- [ ] User manual bahasa Indonesia

---

## Metrik Sukses

| Metrik | Target | Pengukuran |
|--------|--------|------------|
| Test Coverage | >80% | Jest coverage report |
| API Response Time | <200ms | k6 load test |
| Database Query Time | <50ms | Prisma query logging |
| Lighthouse Score | >90 | Chrome DevTools |
| Zero Data Corruption | 100% | Trigger validation pass |

---

## Timeline Estimasi

| Iterasi | Durasi | Cumulative |
|---------|--------|------------|
| 1 | 1 minggu | Week 1 |
| 2 | 2 minggu | Week 3 |
| 3 | 2 minggu | Week 5 |
| 4 | 2 minggu | Week 7 |
| 5 | 2 minggu | Week 9 |
| 6 | 2 minggu | Week 11 |
| 7 | 2 minggu | Week 13 |

**Total**: 13 minggu (3 bulan) untuk MVP production-ready

---

## Prioritas Fitur (MoSCoW)

### Must Have (MVP)
- Double-entry journal
- Invoice & Bill
- Payment allocation
- Basic reports (Trial Balance, P&L, Balance Sheet)

### Should Have
- Fixed asset depreciation
- Bank reconciliation
- Tax calculation (PPN, PPh)

### Could Have
- Recurring transactions
- Multi-currency
- Budget vs Actual

### Won't Have (v1.0)
- Mobile app
- AI-powered insights
- Integration dengan e-Faktur DJP
