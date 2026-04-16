{{config(materialized="view")}}
select
    cast(null as integer) as facility_id,
    cast(null as varchar) as facility_name,
    cast(null as float) as reimbursement_rate,
    cast(null as integer) as stub_col
where 1=0
