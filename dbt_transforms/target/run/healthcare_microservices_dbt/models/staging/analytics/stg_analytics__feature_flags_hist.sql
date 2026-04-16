
  
  create view "healthcare"."dev_staging"."stg_analytics__feature_flags_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."feature_flags_hist"
  );
