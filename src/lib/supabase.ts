import { createClient } from '@supabase/supabase-js'
import type { Database } from '../types/database'

const urlSupabase = import.meta.env.VITE_SUPABASE_URL
const chaveAnonSupabase = import.meta.env.VITE_SUPABASE_ANON_KEY

if (!urlSupabase || !chaveAnonSupabase) {
  throw new Error(
    'Configure VITE_SUPABASE_URL e VITE_SUPABASE_ANON_KEY no arquivo .env antes de iniciar o projeto.',
  )
}

export const supabase = createClient<Database>(urlSupabase, chaveAnonSupabase)
