
  
  create view "healthcare"."dev_marts"."dim_patient__dbt_tmp" as (
    
select
    cast(null as integer) as patient_id,
    cast(null as integer) as patient_sk,
    cast(null as integer) as stub_col
where 1=0
  );
