# Keputusan Arsitektur - Akuntansi Lokal

## Tanggal: 2024-01-15

### 1. Double-Entry dengan Jurnal Immutable

**Keputusan**: Semua transaksi bisnis harus menghasilkan JournalEntry + JournalLine. 
Jurnal dengan status POSTED tidak boleh di-UPDATE atau DELETE. Koreksi hanya via 
jurnal reversal (entry baru dengan reversalOfId).

**Alasan**: 
- Memastikan audit trail lengkap
- Mencegah manipulasi data historis
- Sesuai standar akuntansi PSAK/SAK EMKM

**Konsekuensi**:
- Perlu logic reversal untuk koreksi
- Storage lebih besar (tidak ada delete fisik)

---

### 2. Decimal(19,4) untuk Semua Field Uang

**Keputusan**: DILARANG menggunakan float/double. Semua field moneter menggunakan 
@db.Decimal(19,4).

**Alasan**:
- Menghindari floating-point rounding errors
- Presisi 4 desimal untuk perhitungan pajak yang akurat
- Standar industri akuntansi

**Konsekuensi**:
- Perlu konversi explicit di TypeScript (string → Decimal)
- Library decimal.js atau bignumber.js untuk kalkulasi

---

### 3. Multi-Tenant Ready dengan company_id

**Keputusan**: Semua tabel bisnis WAJIB punya company_id, meski saat ini single-company.

**Alasan**:
- Kesiapan upgrade ke SaaS multi-tenant tanpa migrasi besar
- Isolasi data per perusahaan
- Query optimization dengan composite index

**Konsekuensi**:
- Semua query harus filter by company_id
- Unique constraint harus include company_id

---

### 4. Trigger PostgreSQL untuk Validasi Jurnal

**Keputusan**: Validasi double-entry (debit=credit) dilakukan di trigger PostgreSQL, 
bukan hanya di service layer.

**Alasan**:
- Data integrity di level database
- Mencegah bug di application layer menyebabkan corrupt data
- Defense in depth

**Trigger yang dibuat**:
1. check_journal_balance - SUM(debit)=SUM(credit) per entry
2. check_journal_line_xor - debit XOR credit per baris
3. prevent_posted_journal_change - Blokir UPDATE/DELETE jurnal POSTED
4. prevent_audit_log_change - AuditLog immutable

---

### 5. Idempotency-Key untuk POST Operations

**Keputusan**: Semua endpoint POST yang membuat dokumen WAJIB dukung header 
Idempotency-Key.

**Alasan**:
- Mencegah duplikasi akibat network retry
- Critical untuk payment processing
- Best practice financial systems

**Implementasi**:
- Client generate UUID dan kirim via header
- Server store idempotency_key di table terpisah
- Return response lama jika key sudah ada

---

### 6. Seed Deterministik (Tanpa NOW() atau Random)

**Keputusan**: Seed data HARUS deterministik. Dilarang pakai NOW(), random(), 
atau nilai non-deterministik lainnya.

**Alasan**:
- Reproducibility untuk testing
- Idempotency (seed 2x = hasil sama)
- Debugging lebih mudah

**Implementasi**:
- Tanggal hardcode (misal: 2026-01-15)
- UPSERT by unique key
- Sequence number deterministic

---

### 7. Logika Akuntansi di Service Layer

**Keputusan**: Semua logika akuntansi (posting jurnal, alokasi payment, depresiasi) 
WAJIB ada di service, BUKAN di controller.

**Alasan**:
- Separation of concerns
- Testability (unit test service tanpa HTTP)
- Reusability (bisa dipanggil dari CLI/cron)

---

### 8. Bahasa Indonesia sebagai Default UI

**Keputusan**: UI menggunakan Bahasa Indonesia sebagai default, dengan i18n ready 
untuk English.

**Alasan**:
- Target user: UKM Indonesia
- Kepatuhan regulasi lokal (faktur pajak bahasa Indonesia)
- Kesiapan ekspansi regional

---

## Asumsi yang Dibuat

1. **PostgreSQL 16**: Dipilih karena fitur JSONB dan performa trigger yang baik
2. **Prisma ORM**: Developer productivity > raw SQL performance untuk MVP
3. **Next.js App Router**: Future-proof untuk React 19+ features
4. **Argon2id**: Password hashing algorithm terkuat saat ini

## Trade-offs

| Keputusan | Benefit | Cost |
|-----------|---------|------|
| Immutable journal | Audit trail, compliance | Storage lebih besar |
| Trigger PostgreSQL | Data integrity | Migration lebih kompleks |
| Decimal(19,4) | Presisi akurat | Perlu library tambahan |
| company_id everywhere | Multi-tenant ready | Query lebih verbose |

## Referensi

- SAK EMKM (Standar Akuntansi Keuangan Entitas Mikro Kecil Menengah)
- PSAK 1 (Penyajian Laporan Keuangan)
- QuickBooks API Design Patterns
- Xero Developer Documentation
