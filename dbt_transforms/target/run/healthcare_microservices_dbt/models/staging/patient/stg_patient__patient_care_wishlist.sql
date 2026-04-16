
  
  create view "healthcare"."dev_staging"."stg_patient__patient_care_wishlist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_CUSTOMER"."customer_wishlist"
)

select * from source
  );
