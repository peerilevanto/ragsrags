-- ═══════════════════════════════════════════════════════════════════
-- RAGS HEAVEN — Repairer / Tailor Commission & Ledger Module Schema
-- Supabase / PostgreSQL
-- ═══════════════════════════════════════════════════════════════════

-- ─── 1. REPAIR CATEGORIES (Super User Managed) ───────────────────────
CREATE TABLE IF NOT EXISTS public.repair_categories (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name            TEXT NOT NULL UNIQUE,
    rate_pkr        NUMERIC(10,2) NOT NULL DEFAULT 0,
    color           TEXT DEFAULT 'burgundy',
    active          BOOLEAN DEFAULT TRUE,
    sort_order      INTEGER DEFAULT 0,
    created_at      TIMESTAMPTZ DEFAULT NOW(),
    updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ─── 2. REPAIR DAILY ENTRIES (Repairer → Final Checker Approval) ─────
CREATE TABLE IF NOT EXISTS public.repair_entries (
    id                  UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    ref_no              TEXT NOT NULL,
    repairer_id         TEXT NOT NULL,
    repairer_name       TEXT NOT NULL,
    entry_date          DATE NOT NULL DEFAULT CURRENT_DATE,
    items_breakdown     JSONB NOT NULL DEFAULT '[]'::jsonb,
    total_pcs           INTEGER NOT NULL DEFAULT 0,
    total_amount        NUMERIC(12,2) NOT NULL DEFAULT 0,
    status              TEXT NOT NULL DEFAULT 'Pending Review' CHECK (status IN (
                            'Pending Review', 'Approved', 'Rejected'
                        )),
    checker_id          TEXT,
    checker_name        TEXT,
    approved_pcs        INTEGER DEFAULT 0,
    approved_amount     NUMERIC(12,2) DEFAULT 0,
    rejected_pcs        INTEGER DEFAULT 0,
    approved_breakdown  JSONB DEFAULT '[]'::jsonb,
    checker_notes       TEXT,
    checked_at          TIMESTAMPTZ,
    notes               TEXT,
    created_at          TIMESTAMPTZ DEFAULT NOW(),
    updated_at          TIMESTAMPTZ DEFAULT NOW()
);

-- ─── 3. REPAIR PAYMENTS (Supervisor Payouts — Deducted from Balance) ─
CREATE TABLE IF NOT EXISTS public.repair_payments (
    id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    receipt_no      TEXT NOT NULL,
    repairer_id     TEXT NOT NULL,
    repairer_name   TEXT NOT NULL,
    payment_date    DATE NOT NULL DEFAULT CURRENT_DATE,
    amount          NUMERIC(12,2) NOT NULL DEFAULT 0,
    payment_method  TEXT DEFAULT 'Cash',
    ref_no          TEXT,
    paid_by         TEXT,
    notes           TEXT,
    created_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ═══════════════════════════════════════════════════════════════════
-- DISABLE ROW LEVEL SECURITY & GRANT PERMISSIONS
-- ═══════════════════════════════════════════════════════════════════
ALTER TABLE public.repair_categories DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.repair_entries    DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.repair_payments   DISABLE ROW LEVEL SECURITY;

GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;

-- ═══════════════════════════════════════════════════════════════════
-- SEED DATA
-- ═══════════════════════════════════════════════════════════════════

-- New Repairer Account: Irshad / Shikari
INSERT INTO public.rh_users (id, name, username, password, role)
VALUES ('u_repairer_irshad', 'Irshad', 'irshad', 'Shikari', 'repairer')
ON CONFLICT (username) DO NOTHING;

-- Employee Directory Entry
INSERT INTO public.employees (id, name, role, designation, phone, salary, username, status)
VALUES ('emp_8', 'Irshad', 'repairer', 'Master Repair Tailor (Piece-Rate)', '', 0, 'irshad', 'Active')
ON CONFLICT (id) DO NOTHING;

-- Default Repair Categories & Rates
INSERT INTO public.repair_categories (name, rate_pkr, color, active, sort_order)
VALUES
    ('Mix Item', 70, 'burgundy', TRUE, 1),
    ('Ethnic Sweater', 25, 'gold', TRUE, 2)
ON CONFLICT (name) DO NOTHING;
