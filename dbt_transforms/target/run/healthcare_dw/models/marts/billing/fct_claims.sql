
  
  create view "food_delivery"."dev_marts"."fct_claims__dbt_tmp" as (
    
select
    cast(null as integer) as order_item_id,
    cast(null as integer) as stub_col
where 1=0
  );
