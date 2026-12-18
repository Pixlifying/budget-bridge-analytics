CREATE TABLE public.khata_entry_customers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  phone text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.khata_entry_customers TO authenticated;
GRANT ALL ON public.khata_entry_customers TO service_role;
ALTER TABLE public.khata_entry_customers ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins and managers can manage khata entry customers"
  ON public.khata_entry_customers
  FOR ALL TO authenticated
  USING (public.is_admin_or_manager())
  WITH CHECK (public.is_admin_or_manager());
CREATE INDEX khata_entry_customers_created_at_idx ON public.khata_entry_customers (created_at DESC);
CREATE TRIGGER update_khata_entry_customers_updated_at
  BEFORE UPDATE ON public.khata_entry_customers
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TABLE public.khata_entry_transactions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id uuid NOT NULL REFERENCES public.khata_entry_customers(id) ON DELETE CASCADE,
  type text NOT NULL CHECK (type IN ('debit', 'credit')),
  amount numeric NOT NULL CHECK (amount > 0),
  date date NOT NULL DEFAULT CURRENT_DATE,
  description text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.khata_entry_transactions TO authenticated;
GRANT ALL ON public.khata_entry_transactions TO service_role;
ALTER TABLE public.khata_entry_transactions ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Admins and managers can manage khata entry transactions"
  ON public.khata_entry_transactions
  FOR ALL TO authenticated
  USING (public.is_admin_or_manager())
  WITH CHECK (public.is_admin_or_manager());
CREATE INDEX khata_entry_transactions_customer_date_idx ON public.khata_entry_transactions (customer_id, date, created_at);
CREATE TRIGGER update_khata_entry_transactions_updated_at
  BEFORE UPDATE ON public.khata_entry_transactions
  FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();