select
  cast(user_id as integer) as user_id,
  cast(event_ts as timestamp) as event_ts,
  event_name,
  cast(step_position as integer) as step_position,
  country,
  device_os,
  currency_pref
from {{ ref('vaults_events_100k') }}
