
  
  create view "healthcare"."dev_marts"."fct_claims__dbt_tmp" as (
    
select
    cast(null as integer) as claim_id,
    cast(null as integer) as stub_col
where 1=0
  );
