select
  cast(user_id as integer) as user_id,
  cast(signup_ts as timestamp) as signup_ts,
  country,
  device_os,
  app_version,
  age_band,
  referral_source,
  cast(marketing_opt_in as boolean) as marketing_opt_in,
  cast(risk_score_initial as double) as risk_score_initial,
  cast(kyc_required as boolean) as kyc_required,
  currency_pref_primary
from {{ ref('vaults_users_100k') }}
