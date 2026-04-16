
  
  create view "healthcare"."dev_staging"."stg_patient__patient_referral_incentives__dbt_tmp" as (
    

select * from "healthcare"."RAW_CUSTOMER"."customer_referral_rewards"
  );
