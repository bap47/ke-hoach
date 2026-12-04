-- Bật đồng bộ tức thì (Realtime) cho bảng boards — chạy 1 lần trong Supabase → SQL Editor
alter publication supabase_realtime add table public.boards;
