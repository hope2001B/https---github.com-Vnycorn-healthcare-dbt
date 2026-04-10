
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_care_wishlist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_CUSTOMER"."customer_wishlist"
)

select * from source
  );
