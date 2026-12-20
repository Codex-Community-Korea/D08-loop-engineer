begin;

create schema if not exists tarot_v1_private;
revoke all on schema tarot_v1_private from public;
grant usage on schema tarot_v1_private to anon, authenticated;

create table if not exists tarot_v1_private.season_scores (
  season_start date not null,
  player_key bytea not null,
  age integer not null check (age between 0 and 85),
  wealth bigint not null check (wealth between -1000000000000 and 1000000000000),
  friend integer not null check (friend between 0 and 10000),
  items integer not null check (items between 0 and 500),
  updated_at timestamptz not null default statement_timestamp(),
  primary key (season_start, player_key)
);

alter table tarot_v1_private.season_scores enable row level security;
revoke all on table tarot_v1_private.season_scores from public, anon, authenticated;

create or replace function tarot_v1_private.submit(
  p_token text, p_age integer, p_wealth bigint, p_friend integer, p_items integer
) returns date
language plpgsql security definer set search_path = ''
as $$
declare
  week_start date := pg_catalog.date_trunc('week', statement_timestamp() at time zone 'Asia/Seoul')::date;
begin
  if p_token is null or p_token !~ '^[0-9a-f]{64}$' or p_age is null or p_wealth is null
      or p_friend is null or p_items is null
      or p_age not between 0 and 85 or p_wealth not between -1000000000000 and 1000000000000
      or p_friend not between 0 and 10000 or p_items not between 0 and 500 then
    raise exception using errcode = '22023', message = 'Invalid leaderboard submission';
  end if;
  insert into tarot_v1_private.season_scores as scores (season_start, player_key, age, wealth, friend, items)
    values (week_start, pg_catalog.sha256(pg_catalog.decode(p_token, 'hex')), p_age, p_wealth, p_friend, p_items)
  on conflict (season_start, player_key) do update set
    age = greatest(scores.age, excluded.age),
    wealth = greatest(scores.wealth, excluded.wealth),
    friend = greatest(scores.friend, excluded.friend),
    items = greatest(scores.items, excluded.items),
    updated_at = statement_timestamp()
  where excluded.age > scores.age or excluded.wealth > scores.wealth
    or excluded.friend > scores.friend or excluded.items > scores.items;
  return week_start;
end;
$$;

create or replace function tarot_v1_private.board(p_metric text, p_token text)
returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare
  week_start date := pg_catalog.date_trunc('week', statement_timestamp() at time zone 'Asia/Seoul')::date;
  caller_key bytea;
  result jsonb;
begin
  if p_metric is null or p_metric not in ('age','wealth','friend','items') then
    raise exception using errcode = '22023', message = 'Invalid leaderboard metric';
  end if;
  if p_token is not null then
    if p_token !~ '^[0-9a-f]{64}$' then
      raise exception using errcode = '22023', message = 'Invalid leaderboard viewer';
    end if;
    caller_key := pg_catalog.sha256(pg_catalog.decode(p_token, 'hex'));
  end if;
  with metric_scores as (
    select player_key, case p_metric
      when 'age' then age
      when 'wealth' then wealth
      when 'friend' then friend
      else items
    end as score
    from tarot_v1_private.season_scores
    where season_start = week_start
  ), ranked as (
    select player_key, score, rank() over (order by score desc) as position,
      row_number() over (order by score desc, player_key) as row_order
    from metric_scores
  )
  select jsonb_build_object(
    'season', week_start,
    'count', count(*),
    'top', coalesce(jsonb_agg(jsonb_build_object(
      'name', '여행자 ' || upper(left(encode(player_key, 'hex'), 6)),
      'rank', position, 'score', score, 'mine', coalesce(player_key = caller_key, false)
    ) order by row_order) filter (where row_order <= 10), '[]'::jsonb),
    'mine', (select jsonb_build_object('rank', position, 'score', score)
      from ranked where player_key = caller_key)
  ) into result from ranked;
  return result;
end;
$$;

create or replace function public.tarot_v1_submit_score(
  p_token text, p_age integer, p_wealth bigint, p_friend integer, p_items integer
) returns date
language sql security invoker set search_path = ''
as $$ select tarot_v1_private.submit(p_token, p_age, p_wealth, p_friend, p_items); $$;

create or replace function public.tarot_v1_weekly_ranking(p_metric text, p_token text default null)
returns jsonb
language sql stable security invoker set search_path = ''
as $$ select tarot_v1_private.board(p_metric, p_token); $$;

revoke execute on function tarot_v1_private.submit(text,integer,bigint,integer,integer)
  from public, anon, authenticated;
revoke execute on function tarot_v1_private.board(text,text) from public, anon, authenticated;
revoke execute on function public.tarot_v1_submit_score(text,integer,bigint,integer,integer)
  from public, anon, authenticated;
revoke execute on function public.tarot_v1_weekly_ranking(text,text) from public, anon, authenticated;
grant execute on function tarot_v1_private.submit(text,integer,bigint,integer,integer),
  tarot_v1_private.board(text,text),
  public.tarot_v1_submit_score(text,integer,bigint,integer,integer),
  public.tarot_v1_weekly_ranking(text,text) to anon, authenticated;

notify pgrst, 'reload schema';
commit;
