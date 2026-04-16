{{config(materialized="view")}}
select
    cast(null as integer) as claim_id,
    cast(null as integer) as stub_col
where 1=0
