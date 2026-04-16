
  
  create view "healthcare"."dev_marts"."fct_provider_performance__dbt_tmp" as (
    
select
    cast(null as integer) as provider_id,
    cast(null as integer) as stub_col
where 1=0
  );
