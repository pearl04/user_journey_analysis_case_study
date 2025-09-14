{{ config(materialized='table') }}

WITH cohorts AS (
  SELECT
    device_os,
    COUNT(*)                       AS signups,
    SUM(kyc_w30)                   AS kyc_users,
    SUM(vault_w30)                 AS activated_users,
    SUM(tx_w30)                    AS transacted_users
  FROM {{ ref('onboarding_user_snapshot') }}
  GROUP BY 1
)

SELECT
  device_os,
  signups,
  kyc_users,
  activated_users,
  transacted_users,

  -- conversion out of signups
  ROUND(100.0 * kyc_users        / NULLIF(signups,0), 2) AS pct_signup_to_kyc,
  ROUND(100.0 * activated_users  / NULLIF(signups,0), 2) AS pct_signup_to_activation,
  ROUND(100.0 * transacted_users / NULLIF(signups,0), 2) AS pct_signup_to_tx,

  -- step drop-offs
  ROUND(100.0 * (signups - kyc_users)           / NULLIF(signups,0),        2) AS drop_signup_to_kyc,
  ROUND(100.0 * (kyc_users - activated_users)   / NULLIF(kyc_users,0),      2) AS drop_kyc_to_activation,
  ROUND(100.0 * (activated_users - transacted_users) / NULLIF(activated_users,0), 2) AS drop_activation_to_tx
FROM cohorts
ORDER BY signups DESC
