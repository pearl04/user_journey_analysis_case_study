-- Row counts:
select 'users' tbl, count(*) c from {{ ref('stg_users') }}
union all
select 'events', count(*) from {{ ref('stg_events') }}
union all
select 'txns', count(*) from {{ ref('stg_transactions') }};


-- Orphans - events with no users should be 0
select count(*) as event_orphans
from {{ ref('stg_events') }} e
left join {{ ref('stg_users') }} u using (user_id)
where u.user_id is null;

-- Txns before vault (should be 0/near-0 for our synthetic data):
with first_vault as (
  select user_id, min(event_ts) as vault_ts
  from {{ ref('stg_events') }}
  where event_name = 'create_vault'
  group by 1
)
select count(*) as bad_txns
from {{ ref('stg_transactions') }} t
left join first_vault v using (user_id)
where v.vault_ts is null or t.first_txn_ts < v.vault_ts;
