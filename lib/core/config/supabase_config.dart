/// Supabase Configuration
/// 
/// To use this app with your Supabase instance, you need to:
/// 1. Create a Supabase project at https://supabase.com
/// 2. Get your Project URL and Anon Key
/// 3. Replace the values below
/// 4. Create the required tables in your Supabase database

class SupabaseConfig {
  // Replace with your Supabase URL
  static const String supabaseUrl = 'https://yrmxlowgdvjrnchzeikp.supabase.co';

  // Replace with your Supabase Anon Key
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlybXhsb3dnZHZqcm5jaHplaWtwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI4ODc2ODcsImV4cCI6MjA3ODQ2MzY4N30.XGqTl38GSYIkEP4RV7Q1-0ibAqaXuK7iqV2og-ConOQ';

  /// Required SQL to create tables in Supabase:
  /// 
  /// 1. Users table (optional - Supabase auth handles this):
  /// ```sql
  /// create table if not exists public.users (
  ///   id uuid primary key references auth.users,
  ///   email text not null,
  ///   name text,
  ///   avatar_url text,
  ///   created_at timestamp with time zone default timezone('utc'::text, now()) not null
  /// );
  /// ```
  ///
  /// 2. Tasks table:
  /// ```sql
  /// create table if not exists public.tasks (
  ///   id text primary key,
  ///   title text not null,
  ///   description text,
  ///   priority integer default 3,
  ///   category text default 'General',
  ///   due_date timestamp with time zone,
  ///   completed boolean default false,
  ///   assigned_to_user_id uuid,
  ///   created_by uuid not null references auth.users,
  ///   created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  ///   updated_at timestamp with time zone default timezone('utc'::text, now()) not null,
  ///   "order" integer default 0,
  ///   is_synced boolean default true
  /// );
  /// ```
  ///
  /// 3. Comments table:
  /// ```sql
  /// create table if not exists public.comments (
  ///   id text primary key,
  ///   task_id text not null references public.tasks on delete cascade,
  ///   user_id uuid not null references auth.users,
  ///   user_name text not null,
  ///   content text not null,
  ///   created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  ///   updated_at timestamp with time zone default timezone('utc'::text, now()) not null
  /// );
  /// ```
  ///
  /// 4. Enable Row Level Security (RLS) for security
  /// 5. Create appropriate policies for your tables

  static bool isConfigured() {
    return supabaseUrl != 'https://YOUR_PROJECT_ID.supabase.co' &&
        supabaseAnonKey != 'YOUR_ANON_KEY';
  }
}
