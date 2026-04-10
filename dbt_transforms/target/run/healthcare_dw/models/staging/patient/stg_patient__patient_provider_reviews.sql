
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_provider_reviews__dbt_tmp" as (
    

select * from "food_delivery"."RAW_CUSTOMER"."customer_reviews_written"
  );
