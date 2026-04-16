
  
  create view "healthcare"."dev_staging"."stg_patient__patient_provider_ratings__dbt_tmp" as (
    

select * from "healthcare"."RAW_CUSTOMER"."customer_ratings_given"
  );
