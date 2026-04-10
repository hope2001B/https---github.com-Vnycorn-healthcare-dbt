
  
  create view "food_delivery"."dev_staging"."stg_patient__patient_referral_incentives__dbt_tmp" as (
    

select * from "food_delivery"."RAW_CUSTOMER"."customer_referral_rewards"
  );
