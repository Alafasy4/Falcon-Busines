-- Add payment_ref column to orders table to support payment reconciliation
ALTER TABLE orders ADD COLUMN IF NOT EXISTS payment_ref TEXT;
CREATE INDEX IF NOT EXISTS idx_orders_payment_ref ON orders (payment_ref);