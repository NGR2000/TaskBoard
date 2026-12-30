-- keep-alive 用。Supabase の SQL Editor に貼って Run する（何度実行しても安全）。
-- 同じ内容は schema.sql の末尾にも入っている。

-- ---------------------------------------------------------------------
-- keep-alive（Supabase の無料プロジェクトは「活動なし」が7日続くと自動停止の予告が来る）
-- Worker が毎日、この関数を呼んで1行を書き換える。読むだけでは「活動」と数えられないため。
-- 匿名（anon）に許すのは touch_keepalive() だけ。テーブルには誰も直接さわれない。
-- ---------------------------------------------------------------------
create table if not exists public.keepalive (
  id int primary key default 1 check (id = 1),
  last_ping timestamptz not null default now(),
  pings bigint not null default 0
);
alter table public.keepalive enable row level security;
revoke all on table public.keepalive from public, anon, authenticated;

create or replace function public.touch_keepalive()
returns timestamptz
language sql
security definer
set search_path = public
as $$
  insert into public.keepalive (id, last_ping, pings) values (1, now(), 1)
  on conflict (id) do update set last_ping = now(), pings = public.keepalive.pings + 1
  returning last_ping;
$$;
revoke execute on function public.touch_keepalive() from public;
grant execute on function public.touch_keepalive() to anon, authenticated;
