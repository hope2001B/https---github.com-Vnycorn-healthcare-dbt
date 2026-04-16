{{
    config(
        materialized='view',
        tags=['data_quality', 'uniqueness', 'severity_error']
    )
}}

-- Duplicate provider records by email indicate onboarding issues
-- Severity: ERROR - duplicate providers cause earnings and dispatch conflicts

with duplicates as (
    select
        lower(email) as email_lower,
        count(*) as duplicate_count,
        string_agg(cast(provider_id as varchar), ', ') as provider_ids
    from {{ ref('stg_provider__providers') }}
    where email is not null
    group by lower(email)
    having count(*) > 1
)

select
    'duplicate_providers' as check_name,
    'ERROR' as severity,
    'provider' as entity_type,
    provider_ids as entity_id,
    'duplicate_natural_key' as issue_type,
    'Email "' || email_lower || '" is shared by ' || cast(duplicate_count as varchar)
        || ' provider records (IDs: ' || provider_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates





