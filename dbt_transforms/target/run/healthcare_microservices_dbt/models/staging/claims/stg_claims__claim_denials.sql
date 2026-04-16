
  
  create view "healthcare"."dev_staging"."stg_claims__claim_denials__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."chargebacks"
),
renamed as (
    select
        chargeback_id,
        chargeback_uuid,
        payment_id,
        order_id             as appointment_id,
        customer_id          as patient_id,
        reason_id,
        amount,
        currency,
        status,
        stage,
        card_network,
        arn,
        case_number,
        bank_reference,
        is_fraud,
        evidence_due_date,
        evidence_submitted_at,
        resolved_at,
        outcome,
        recovery_amount,
        received_at,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
