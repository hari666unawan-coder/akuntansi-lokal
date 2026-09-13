-- Migration 2: Trigger PostgreSQL untuk Integritas Jurnal
-- Dibuat terpisah dari schema untuk memenuhi prinsip #9

-- ============================================
-- TRIGGER 1: check_journal_balance
-- Memastikan SUM(debit) = SUM(credit) per JournalEntry
-- ============================================

CREATE OR REPLACE FUNCTION check_journal_balance()
RETURNS TRIGGER AS $$
DECLARE
  total_debit DECIMAL(19,4);
  total_credit DECIMAL(19,4);
  balance_diff DECIMAL(19,4);
BEGIN
  -- Hitung total debit dan credit untuk entry ini
  SELECT COALESCE(SUM(debit), 0), COALESCE(SUM(credit), 0)
  INTO total_debit, total_credit
  FROM journal_lines
  WHERE entryId = NEW.entryId;
  
  -- Hitung selisih (harus 0)
  balance_diff := total_debit - total_credit;
  
  -- Toleransi pembulatan sangat kecil (0.01)
  IF ABS(balance_diff) > 0.01 THEN
    RAISE EXCEPTION 'Jurnal tidak balance: Debit=%, Credit=%, Selisih=%', 
      total_debit, total_credit, balance_diff;
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_check_journal_balance ON journal_lines;

CREATE TRIGGER trg_check_journal_balance
AFTER INSERT OR UPDATE ON journal_lines
FOR EACH ROW
EXECUTE FUNCTION check_journal_balance();

-- ============================================
-- TRIGGER 2: check_journal_line_xor
-- Memastikan setiap baris hanya punya debit ATAU credit (XOR)
-- ============================================

CREATE OR REPLACE FUNCTION check_journal_line_xor()
RETURNS TRIGGER AS $$
BEGIN
  -- Tidak boleh ada debit DAN credit > 0 di baris yang sama
  IF NEW.debit > 0 AND NEW.credit > 0 THEN
    RAISE EXCEPTION 'Jurnal line tidak boleh memiliki debit (%) dan credit (%) sekaligus', 
      NEW.debit, NEW.credit;
  END IF;
  
  -- Minimal salah satu harus > 0 (tidak boleh semua 0)
  IF NEW.debit = 0 AND NEW.credit = 0 THEN
    RAISE EXCEPTION 'Jurnal line harus memiliki debit atau credit > 0';
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_check_journal_line_xor ON journal_lines;

CREATE TRIGGER trg_check_journal_line_xor
BEFORE INSERT OR UPDATE ON journal_lines
FOR EACH ROW
EXECUTE FUNCTION check_journal_line_xor();

-- ============================================
-- TRIGGER 3: prevent_posted_journal_change
-- Blokir UPDATE/DELETE pada jurnal dengan status POSTED
-- ============================================

CREATE OR REPLACE FUNCTION prevent_posted_journal_change()
RETURNS TRIGGER AS $$
BEGIN
  -- Cek jika jurnal sudah POSTED
  IF OLD.status = 'POSTED' THEN
    RAISE EXCEPTION 'Tidak dapat mengubah jurnal yang sudah POSTED (ID: %). Gunakan reversal untuk koreksi.', 
      OLD.id;
  END IF;
  
  -- Untuk DELETE, cek juga status REVERSED
  IF TG_OP = 'DELETE' AND OLD.status = 'REVERSED' THEN
    RAISE EXCEPTION 'Tidak dapat menghapus jurnal yang sudah di-reverse (ID: %)', OLD.id;
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_prevent_posted_journal_update ON journal_entries;

CREATE TRIGGER trg_prevent_posted_journal_update
BEFORE UPDATE ON journal_entries
FOR EACH ROW
EXECUTE FUNCTION prevent_posted_journal_change();

DROP TRIGGER IF EXISTS trg_prevent_posted_journal_delete ON journal_entries;

CREATE TRIGGER trg_prevent_posted_journal_delete
BEFORE DELETE ON journal_entries
FOR EACH ROW
EXECUTE FUNCTION prevent_posted_journal_change();

-- ============================================
-- TRIGGER 4: prevent_audit_log_change
-- AuditLog bersifat IMMUTABLE (tidak ada UPDATE/DELETE)
-- ============================================

CREATE OR REPLACE FUNCTION prevent_audit_log_change()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'UPDATE' THEN
    RAISE EXCEPTION 'AuditLog tidak dapat di-update (ID: %)', OLD.id;
  END IF;
  
  IF TG_OP = 'DELETE' THEN
    RAISE EXCEPTION 'AuditLog tidak dapat dihapus (ID: %)', OLD.id;
  END IF;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_prevent_audit_log_update ON audit_logs;

CREATE TRIGGER trg_prevent_audit_log_update
BEFORE UPDATE ON audit_logs
FOR EACH ROW
EXECUTE FUNCTION prevent_audit_log_change();

DROP TRIGGER IF EXISTS trg_prevent_audit_log_delete ON audit_logs;

CREATE TRIGGER trg_prevent_audit_log_delete
BEFORE DELETE ON audit_logs
FOR EACH ROW
EXECUTE FUNCTION prevent_audit_log_change();

-- ============================================
-- COMMENT UNTUK DOKUMENTASI
-- ============================================

COMMENT ON FUNCTION check_journal_balance() IS 
  'Trigger untuk memastikan SUM(debit) = SUM(credit) per JournalEntry. Toleransi 0.01 untuk pembulatan.';

COMMENT ON FUNCTION check_journal_line_xor() IS 
  'Trigger untuk memastikan setiap JournalLine hanya memiliki debit ATAU credit (XOR), bukan keduanya.';

COMMENT ON FUNCTION prevent_posted_journal_change() IS 
  'Trigger untuk mencegah perubahan pada jurnal yang sudah POSTED. Koreksi harus via reversal.';

COMMENT ON FUNCTION prevent_audit_log_change() IS 
  'Trigger untuk membuat AuditLog immutable (tidak dapat di-update atau di-delete).';
