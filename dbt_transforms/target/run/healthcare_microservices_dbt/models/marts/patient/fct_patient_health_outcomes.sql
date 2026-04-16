
  
  create view "healthcare"."dev_marts"."fct_patient_health_outcomes__dbt_tmp" as (
    
select
    cast(null as integer) as patient_id,
    cast(null as integer) as stub_col
where 1=0
  );
