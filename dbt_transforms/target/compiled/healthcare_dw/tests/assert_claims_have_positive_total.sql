-- Appointments should have a non-negative total amount
select
    appointment_id,
    total_amount
from "food_delivery"."dev_staging"."stg_appointments__appointments"
where total_amount < 0