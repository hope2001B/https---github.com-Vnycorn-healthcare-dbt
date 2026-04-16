
  
  create view "healthcare"."dev_staging"."stg_claims__claim_fraud_alerts__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."fraud_alerts"
),
renamed as (
    select
        alert_id,
        alert_uuid,
        payment_id,
        customer_id          as patient_id,
        rule_id,
        alert_type,
        risk_score,
        risk_level,
        alert_reason,
        triggered_rules,
        status,
        auto_action_taken,
        reviewed_by,
        review_outcome,
        review_notes,
        false_positive,
        alerted_at,
        reviewed_at,
        created_at
    from source
)

select * from renamed
  );
