
  
  create view "food_delivery"."dev"."dq_duplicate_ratings__dbt_tmp" as (
    

-- Duplicate tips/ratings for the same patient and appointment
-- Severity: WARNING - duplicate ratings skew quality metrics

with duplicates as (
    select
        customer_id,
        order_id,
        count(*) as duplicate_count,
        string_agg(cast(tip_id as varchar), ', ') as tip_ids
    from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
    where customer_id is not null
      and order_id is not null
    group by customer_id, order_id
    having count(*) > 1
)

select
    'duplicate_ratings' as check_name,
    'WARNING' as severity,
    'tip' as entity_type,
    tip_ids as entity_id,
    'duplicate_composite_key',
    'patient ' || cast(customer_id as varchar) || ' has '
        || cast(duplicate_count as varchar) || ' tips/ratings for appointment '
        || cast(order_id as varchar) || ' (tip_ids: ' || tip_ids || ')'
    as issue_details,
    current_timestamp as checked_at

from duplicates
  );
