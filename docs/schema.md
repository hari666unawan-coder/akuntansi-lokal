# Schema Database - Akuntansi Lokal

## Overview

Database dirancang untuk sistem akuntansi double-entry dengan prinsip:
- **Immutable journal**: Jurnal yang sudah POSTED tidak dapat diubah
- **Multi-tenant ready**: company_id di semua tabel bisnis
- **Decimal precision**: Semua field uang menggunakan Decimal(19,4)
- **Audit trail**: AuditLog untuk tracking semua perubahan

## Model Utama

### 1. Company & User
- `Company`: Data perusahaan (multi-tenant)
- `User`: Pengguna sistem dengan role-based access

### 2. Chart of Accounts (COA)
- `Account`: Daftar akun dengan hierarki (parentId)
- Tipe: ASSET, LIABILITY, EQUITY, REVENUE, EXPENSE

### 3. Jurnal
- `JournalEntry`: Header jurnal (tanggal, status, source)
- `JournalLine`: Baris jurnal (debit/credit, accountId)
- Invariant: SUM(debit) = SUM(credit) per entry

### 4. Entitas Bisnis
- `Customer`: Pelanggan untuk penjualan
- `Vendor`: Pemasok untuk pembelian
- `Product`: Barang/jasa yang dijual

### 5. Transaksi
- `Invoice`: Faktur penjualan
- `Bill`: Faktur pembelian
- `Payment`: Pembayaran (incoming/outgoing)
- `Expense`: Pengeluaran kas kecil

### 6. Aset & Pajak
- `FixedAsset`: Aset tetap dengan depresiasi
- `TaxRate`: Tarif pajak (PPN, PPh)

### 7. Period Closing
- `AccountingPeriod`: Periode akuntansi (bulan/tahun)
- Status: OPEN, SOFT_CLOSED, HARD_CLOSED

## Enum Types

```typescript
AccountType = ASSET | LIABILITY | EQUITY | REVENUE | EXPENSE
JournalStatus = DRAFT | POSTED | REVERSED
JournalSource = MANUAL | INVOICE | BILL | PAYMENT | CREDIT_NOTE | 
                DEBIT_NOTE | EXPENSE | DEPRECIATION | CLOSING | REVERSAL
InvoiceStatus = DRAFT | APPROVED | PARTIALLY_PAID | PAID | OVERDUE | CANCELLED
ProductType = GOODS | SERVICE
PeriodStatus = OPEN | SOFT_CLOSED | HARD_CLOSED
```

## Trigger PostgreSQL

1. **check_journal_balance**: Memastikan debit = credit per entry
2. **check_journal_line_xor**: Setiap baris hanya punya debit ATAU credit
3. **prevent_posted_journal_change**: Blokir UPDATE/DELETE jurnal POSTED
4. **prevent_audit_log_change**: AuditLog immutable

## Relasi Kunci

- JournalEntry 1—N JournalLine
- JournalEntry.reversalOfId → JournalEntry (self-reference)
- Invoice 1—N InvoiceLine
- Payment N—N Invoice/Bill via PaymentAllocation
- Account.parentId → Account (hierarki COA)

## Index Strategy

- company_id di semua tabel untuk query multi-tenant
- Composite index untuk lookup period + status
- Unique constraint untuk nomor dokumen (invoiceNumber, billNumber)
