// =====================================================================
// MyDay app configuration
// =====================================================================
// Replace the two placeholder values below with the credentials you
// copied from Supabase in Phase 3.
//
// IMPORTANT:
//   - These two values are SAFE to commit and deploy publicly.
//     They're the anon/public credentials, designed for browser code.
//     Your row-level security policies in Supabase keep your data
//     protected regardless.
//   - Do NOT replace these with your service_role key. Ever.
//
// =====================================================================

window.MYDAY_CONFIG = {
  // Paste your Project URL here, between the quotes.
  // Looks like: "https://abcdefghijk.supabase.co"
  SUPABASE_URL: "https://xxcgryckwamzykzwcsrp.supabase.co",

  // Paste your anon (public) key here, between the quotes.
  // Looks like: "eyJhbGciOiJI..." (very long string starting with eyJ)
  // Or newer format: "sb_publishable_..."
  // AUD-3 (A4, 7 Dec 2026): now the publishable key. Supabase deprecates the old eyJ... keys by the end of 2026.
  // KEY-1 (8 Dec 2026): the old keys are switched off in Supabase. Only this publishable key works.
  SUPABASE_ANON_KEY: "sb_publishable_o9CWGFZ4XrY6v7WOtJU5cA_3S-rbgOE"
};
