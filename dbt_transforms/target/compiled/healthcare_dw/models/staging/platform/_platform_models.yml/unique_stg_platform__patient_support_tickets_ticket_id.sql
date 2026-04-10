
    
    

select
    ticket_id as unique_field,
    count(*) as n_records

from "food_delivery"."dev_staging"."stg_platform__patient_support_tickets"
where ticket_id is not null
group by ticket_id
having count(*) > 1


