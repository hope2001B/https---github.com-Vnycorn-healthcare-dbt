{{
    config(
        materialized='view',
        tags=['data_quality', 'duplicates', 'warning']
    )
}}
/*
    Data Quality Check: Duplicate Providers
    Description: Identifies provider records that may be duplicates
    based on license number or NPI matching.
    Severity: WARNING
    - Same provider registered multiple times is suspicious
    - May indicate data entry errors
    Remediation Steps:
    1. Verify provider identity
    2. Check for shared NPI scenarios
    3. Merge duplicate provider records
*/
with providers as (
    select
        provider_id,
        ssn_last_four,
        ssn_last_four,
        first_name,
        last_name,
        specialty,
        created_at
    from {{ ref('stg_provider__providers') }}
),
npi_duplicates as (
    select
        ssn_last_four,
        count(*) as provider_count,
        array_agg(provider_id) as provider_ids
    from providers
    where ssn_last_four is not null
    group by ssn_last_four
    having count(*) > 1
),
license_duplicates as (
    select
        ssn_last_four,
        count(*) as provider_count,
        array_agg(provider_id) as provider_ids
    from providers
    where ssn_last_four is not null
    group by ssn_last_four
    having count(*) > 1
)
select
    'dq_duplicate_providers' as check_name,
    'ERROR' as severity,
    'ssn_last_four' as duplicate_type,
    ssn_last_four as identifier,
    null as ssn_last_four,
    provider_count,
    provider_ids,
    'Same NPI with multiple records - investigate and merge' as remediation,
    current_timestamp as checked_at
from npi_duplicates
union all
select
    'dq_duplicate_providers' as check_name,
    'WARNING' as severity,
    'ssn_last_four' as duplicate_type,
    null as identifier,
    ssn_last_four,
    provider_count,
    provider_ids,
    'Same license number with multiple records - verify and merge' as remediation,
    current_timestamp as checked_at
from license_duplicates
order by provider_count desc

