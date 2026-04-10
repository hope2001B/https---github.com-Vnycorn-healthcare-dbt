
    
    

with child as (
    select order_id as from_field
    from "food_delivery"."dev_staging"."stg_platform__patient_support_tickets"
    where order_id is not null
),

parent as (
    select order_id as to_field
    from "food_delivery"."dev_staging"."stg_platform__appointment_cancellation_reasons"
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null


