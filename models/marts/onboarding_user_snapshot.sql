{{ config(materialized='table') }}

WITH users AS (
  SELECT
    user_id,
    signup_ts,
    DATE_TRUNC('day', signup_ts) AS signup_day,
    country,
    device_os,
    currency_pref_primary
  FROM {{ ref('stg_users') }}
),
events AS (
  SELECT
    user_id,
    event_name,
    event_ts
  FROM {{ ref('stg_events') }}
),
tx AS (
  SELECT
    user_id,
    first_txn_ts
  FROM {{ ref('stg_transactions') }}
),
firsts AS (
  SELECT
    u.user_id,
    u.signup_ts,
    u.signup_day,
    u.country,
    u.device_os,
    u.currency_pref_primary,

  MIN(CASE WHEN e.event_name = 'kyc_approved' THEN e.event_ts END) AS first_kyc_ts,
MIN(CASE WHEN e.event_name = 'create_vault'  THEN e.event_ts END) AS first_vault_ts,
MIN(CASE WHEN e.event_name = 'first_transaction' THEN e.event_ts END) AS first_tx_ts,

  FROM users u
  LEFT JOIN events e USING (user_id)
  LEFT JOIN tx     t USING (user_id)
  GROUP BY 1,2,3,4,5,6
)
SELECT
  *,
  -- window flags (7/14/30 days)
  CASE WHEN first_kyc_ts   IS NOT NULL AND first_kyc_ts   <= signup_ts + INTERVAL 7  DAY THEN 1 ELSE 0 END AS kyc_w7,
  CASE WHEN first_kyc_ts   IS NOT NULL AND first_kyc_ts   <= signup_ts + INTERVAL 14 DAY THEN 1 ELSE 0 END AS kyc_w14,
  CASE WHEN first_kyc_ts   IS NOT NULL AND first_kyc_ts   <= signup_ts + INTERVAL 30 DAY THEN 1 ELSE 0 END AS kyc_w30,

  CASE WHEN first_vault_ts IS NOT NULL AND first_vault_ts <= signup_ts + INTERVAL 7  DAY THEN 1 ELSE 0 END AS vault_w7,
  CASE WHEN first_vault_ts IS NOT NULL AND first_vault_ts <= signup_ts + INTERVAL 14 DAY THEN 1 ELSE 0 END AS vault_w14,
  CASE WHEN first_vault_ts IS NOT NULL AND first_vault_ts <= signup_ts + INTERVAL 30 DAY THEN 1 ELSE 0 END AS vault_w30,

  CASE WHEN first_tx_ts    IS NOT NULL AND first_tx_ts    <= signup_ts + INTERVAL 7  DAY THEN 1 ELSE 0 END AS tx_w7,
  CASE WHEN first_tx_ts    IS NOT NULL AND first_tx_ts    <= signup_ts + INTERVAL 14 DAY THEN 1 ELSE 0 END AS tx_w14,
  CASE WHEN first_tx_ts    IS NOT NULL AND first_tx_ts    <= signup_ts + INTERVAL 30 DAY THEN 1 ELSE 0 END AS tx_w30,

  DATE_DIFF('day', signup_ts, first_vault_ts) AS days_to_activation
FROM firsts
