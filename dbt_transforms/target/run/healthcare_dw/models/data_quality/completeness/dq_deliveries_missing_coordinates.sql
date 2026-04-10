
  
  create view "food_delivery"."dev"."dq_deliveries_missing_coordinates__dbt_tmp" as (
     select 1 as stub_col where 1=0
  );
