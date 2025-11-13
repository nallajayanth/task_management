-- ============================================
-- Supabase Database Setup Script
-- Run this in your Supabase SQL Editor
-- ============================================

-- 1. CREATE TASKS TABLE
-- This is the main table for your task management app
CREATE TABLE IF NOT EXISTS public.tasks (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT DEFAULT '',
  priority INTEGER NOT NULL DEFAULT 3,
  category TEXT NOT NULL DEFAULT 'General',
  due_date TIMESTAMP WITH TIME ZONE,
  completed BOOLEAN NOT NULL DEFAULT FALSE,
  assigned_to_user_id TEXT,
  created_by TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
  "order" INTEGER DEFAULT 0,
  is_synced BOOLEAN NOT NULL DEFAULT TRUE
);

-- 2. CREATE COMMENTS TABLE (Optional - for task comments)
CREATE TABLE IF NOT EXISTS public.comments (
  id BIGSERIAL PRIMARY KEY,
  task_id TEXT NOT NULL REFERENCES public.tasks(id) ON DELETE CASCADE,
  user_id TEXT NOT NULL,
  user_name TEXT,
  content TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- 3. CREATE INDEXES FOR PERFORMANCE
CREATE INDEX IF NOT EXISTS idx_tasks_created_by ON public.tasks(created_by);
CREATE INDEX IF NOT EXISTS idx_tasks_completed ON public.tasks(completed);
CREATE INDEX IF NOT EXISTS idx_tasks_category ON public.tasks(category);
CREATE INDEX IF NOT EXISTS idx_tasks_priority ON public.tasks(priority);
CREATE INDEX IF NOT EXISTS idx_comments_task_id ON public.comments(task_id);
CREATE INDEX IF NOT EXISTS idx_comments_user_id ON public.comments(user_id);

-- 4. ENABLE ROW LEVEL SECURITY (RLS)
ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.comments ENABLE ROW LEVEL SECURITY;

-- 5. CREATE RLS POLICIES FOR TASKS TABLE

-- Allow authenticated users to see all tasks (adjust if needed for privacy)
CREATE POLICY "Enable read access for authenticated users" ON public.tasks
  FOR SELECT USING (true);

-- Allow authenticated users to insert tasks
CREATE POLICY "Enable insert for authenticated users" ON public.tasks
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- Allow users to update their own tasks
CREATE POLICY "Enable update for task creators" ON public.tasks
  FOR UPDATE USING (created_by = auth.uid()) WITH CHECK (created_by = auth.uid());

-- Allow users to delete their own tasks
CREATE POLICY "Enable delete for task creators" ON public.tasks
  FOR DELETE USING (created_by = auth.uid());

-- 6. CREATE RLS POLICIES FOR COMMENTS TABLE

-- Allow authenticated users to see all comments
CREATE POLICY "Enable read access for authenticated users" ON public.comments
  FOR SELECT USING (true);

-- Allow authenticated users to insert comments
CREATE POLICY "Enable insert for authenticated users" ON public.comments
  FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- Allow users to update their own comments
CREATE POLICY "Enable update for comment authors" ON public.comments
  FOR UPDATE USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());

-- Allow users to delete their own comments
CREATE POLICY "Enable delete for comment authors" ON public.comments
  FOR DELETE USING (user_id = auth.uid());

-- 7. INSERT SAMPLE DATA (Optional - for testing)
INSERT INTO public.tasks (id, title, description, priority, category, due_date, completed, created_by, assigned_to_user_id)
VALUES 
  ('1', 'Design new UI components', 'Create design mockups for dashboard', 4, 'Design', NOW() + INTERVAL '2 days', FALSE, 'system', 'John Doe'),
  ('2', 'Implement authentication', 'Add JWT authentication with refresh tokens', 5, 'Backend', NOW() + INTERVAL '1 day', FALSE, 'system', 'Jane Smith'),
  ('3', 'Write documentation', 'Update API documentation', 2, 'Documentation', NOW() + INTERVAL '5 days', TRUE, 'system', 'Mike Johnson')
ON CONFLICT (id) DO NOTHING;

-- Verify tables were created
SELECT 'Tasks table created successfully' AS status;
SELECT COUNT(*) as task_count FROM public.tasks;
SELECT COUNT(*) as comment_count FROM public.comments;
