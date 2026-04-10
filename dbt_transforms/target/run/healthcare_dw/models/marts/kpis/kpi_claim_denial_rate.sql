
  
    
    

    create  table
      "food_delivery"."dev_marts"."kpi_claim_denial_rate__dbt_tmp"
  
    as (
      -- kpi_claim_denial_rate.sql


select
    date_trunc('month', submission_date) as month,
    count(*) as total_claims,
    sum(case when claim_status = 'denied' then 1 else 0 end) as denied_claims,
    round(100.0 * sum(case when claim_status = 'denied' then 1 else 0 end) / count(*), 1) as denial_rate,
    round(avg(days_to_adjudication), 1) as avg_days_to_adjudication,
    sum(billed_amount) as total_billed,
    sum(insurance_paid_amount) as total_paid
from "food_delivery"."dev_staging"."stg_claims__claims"
group by 1
order by 1
    );
  
  