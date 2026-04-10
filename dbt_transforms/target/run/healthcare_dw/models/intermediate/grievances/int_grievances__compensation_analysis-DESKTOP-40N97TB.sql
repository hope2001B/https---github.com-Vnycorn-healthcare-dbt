
  
  create view "food_delivery"."dev_intermediate"."int_grievances__compensation_analysis__dbt_tmp" as (
    

/*
    Compensation and Credit Analysis

    Analyzes compensation requests associated with support tickets, including
    types of compensation granted, amounts, and approval patterns. Helps
    track the financial impact of patient support issues.

    Grain: One row per compensation request
    Primary key: compensation_request_id (from stg_grievances__grievance_compensation_requests)
*/

with compensation_requests as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_compensation_requests"
),

compensation_types as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_compensation_types"
),

tickets as (
    select * from "food_delivery"."dev_staging"."stg_grievances__grievance_tickets"
),

categories as (
    select * from "food_delivery"."dev_staging"."stg_grievances__ticket_categories"
),

encounters as (
    select * from "food_delivery"."dev_staging"."stg_appointments__appointments"
),

final as (
    select
        -- Compensation identifiers
        cr.request_id as compensation_request_id,
        


    MD5(
        COALESCE(CAST(cr.request_id AS VARCHAR), '_NULL_')
    )

 as compensation_key,
        cr.ticket_id,

        -- Compensation details
        cr.comp_type_id,
        ct.name as compensation_type_name,
        cr.requested_amount as compensation_amount,
        cr.status as compensation_status,
        cr.reason as compensation_reason,

        -- Ticket context
        t.customer_id,
        t.order_id,
        t.category_id,
        cat.name as category_name,
        t.channel,
        t.priority_id,

        -- encounter context for cost analysis
        o.total_amount as encounter_total_amount,
        null::numeric as encounter_subtotal,

        -- Compensation as percentage of encounter value
        


    ROUND(
        CASE
            WHEN o.total_amount IS NULL OR o.total_amount = 0
            THEN 0
            ELSE (CAST(cr.requested_amount AS DOUBLE) / CAST(o.total_amount AS DOUBLE)) * 100
        END,
        2
    )

 as compensation_pct_of_encounter,

        -- Compensation tier
        case
            when cr.requested_amount <= 5 then 'small'
            when cr.requested_amount <= 15 then 'medium'
            when cr.requested_amount <= 30 then 'large'
            else 'extra_large'
        end as compensation_tier,

        -- Timestamps
        cr.created_at as compensation_requested_at,
        t.created_at as ticket_created_at,

        -- Time from ticket creation to compensation request
        case
            when cr.created_at is not null and t.created_at is not null
            then date_diff('minute', t.created_at, cr.created_at)
            else null
        end as time_to_compensation_minutes,

        -- Date dimensions
        date(cr.created_at) as compensation_date

    from compensation_requests cr
    left join compensation_types ct on cr.comp_type_id = ct.comp_type_id
    left join tickets t on cr.ticket_id = t.ticket_id
    left join categories cat on t.category_id = cat.category_id
    left join encounters o on t.order_id = o.order_id
)

select * from final
  );
