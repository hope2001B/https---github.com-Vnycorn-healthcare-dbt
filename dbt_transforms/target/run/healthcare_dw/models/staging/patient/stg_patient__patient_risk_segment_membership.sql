
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_risk_segment_membership__dbt_tmp" as (
    

select * from "food_delivery"."RAW_CUSTOMER"."customer_segment_membership"
  );
