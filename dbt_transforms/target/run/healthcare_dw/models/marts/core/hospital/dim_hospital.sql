
  
  create view "food_delivery"."dev_marts"."dim_hospital__dbt_tmp" as (
    
select
    cast(null as integer) as restaurant_id,
    cast(null as varchar) as restaurant_name,
    cast(null as float) as reimbursement_rate,
    cast(null as integer) as stub_col
where 1=0
  );
