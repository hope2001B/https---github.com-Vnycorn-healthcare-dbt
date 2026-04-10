-- Providers should have reimbursement rates 0-1
select
    restaurant_id as facility_id,
    reimbursement_rate
from "food_delivery"."dev_marts"."dim_hospital"
where reimbursement_rate::float < 0 or reimbursement_rate::float > 1