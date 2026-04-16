
  
  create view "healthcare"."dev_staging"."stg_analytics__session_data_hist__dbt_tmp" as (
    

select * from "healthcare"."RAW_ANALYTICS"."session_data_hist"
  );
