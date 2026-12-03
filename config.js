// Supabase connection. The anon key is safe to publish: the database's
// row-level security only lets signed-in members read or change data.
window.HA_CONFIG = {
  supabaseUrl: "YOUR_SUPABASE_URL",
  supabaseAnonKey: "YOUR_SUPABASE_ANON_KEY"
};
