
  
  create view "healthcare"."dev_staging"."stg_claims__claim_dispute_resolutions__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PAYMENTS"."dispute_resolutions"
)

select * from source
  );
