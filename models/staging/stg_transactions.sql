select
  cast(user_id as integer) as user_id,
  cast(first_txn_ts as timestamp) as first_txn_ts,
  txn_type,
  cast(amount as double) as amount,
  currency,
  payin_method
from {{ ref('vaults_first_transactions') }}
