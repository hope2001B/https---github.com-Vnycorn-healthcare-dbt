
  
    
    

    create  table
      "food_delivery"."dev_intermediate"."int_claims__claims_processing__dbt_tmp"
  
    as (
      

with claims as (
    select * from "food_delivery"."dev_staging"."stg_claims__claims"
),

line_items as (
    select
        order_item_id,
        count(*) as total_line_items,
        string_agg(distinct restriction_type, ', ') as icd_codes,
        string_agg(distinct cpt_code, ', ') as cpt_codes,
        sum(line_billed_amount) as total_line_billed,
        sum(line_insurance_paid) as total_line_insurance_paid,
        sum(case when line_status = 'denied' then 1 else 0 end) as denied_line_items
    from "food_delivery"."dev_staging"."stg_claims__claim_line_items"
    group by order_item_id
),

final as (
    select
        -- Keys
        c.order_item_id,
        c.customer_id,
        c.customer_id,
        c.restaurant_id,
        c.order_id,
        c.plan_id,

        -- Claim details
        c.claim_type,
        c.claim_status,
        c.service_date,
        c.submission_date,

        -- Medical codes from line items
        l.icd_codes,
        l.cpt_codes,
        l.total_line_items,
        l.denied_line_items,

        -- Financial summary
        c.billed_amount,
        c.allowed_amount,
        c.insurance_paid_amount,
        c.patient_paid_amount,
        c.adjustment_amount,
        c.outstanding_amount,

        -- Financial ratios
        case
            when c.billed_amount = 0 then 0
            else round(100.0 * c.insurance_paid_amount / c.billed_amount, 1)
        end as insurance_payment_rate,

        case
            when c.billed_amount = 0 then 0
            else round(100.0 * c.patient_paid_amount / c.billed_amount, 1)
        end as patient_responsibility_rate,

        -- Processing metrics
        c.days_to_adjudication,
        c.days_to_payment,
        c.adjudication_date,
        c.payment_date,

        -- Denial info
        c.denial_reason,
        c.denial_code,
        c.appeal_status,

        -- Claim classification
        case
            when c.claim_status = 'denied' then 'denied'
            when c.claim_status = 'approved'
                and c.outstanding_amount > 0 then 'partially_paid'
            when c.claim_status = 'approved'
                and c.outstanding_amount = 0 then 'fully_paid'
            when c.claim_status = 'pending' then 'pending'
            else 'other'
        end as claim_resolution_status,

        -- Processing speed
        case
            when c.days_to_adjudication <= 7 then 'fast'
            when c.days_to_adjudication <= 30 then 'standard'
            else 'slow'
        end as processing_speed,

        -- Timestamps
        c.created_at,
        c.updated_at

    from claims c
    left join line_items l on c.order_item_id = l.order_item_id
)

select * from final
    );
  
  