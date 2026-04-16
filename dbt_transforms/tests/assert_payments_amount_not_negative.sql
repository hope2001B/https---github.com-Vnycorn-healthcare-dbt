-- Claim billed amounts should not be negative
select
    claim_id,
    billed_amount
from {{ ref('stg_claims__claims') }}
where billed_amount < 0
