{{
    config(
        materialized = 'incremental',
        incremental_strategy = 'append'
    )

}}

with flattened_outputs as (
select 
rf.HASH_KEY,
rf.BLOCK_NUMBER,
rf.BLOCK_TIMESTAMP,
rf.IS_COINBASE,
t.VALUE:address::STRING AS OUTPUT_address,
t.VALUE:value::FLOAT AS OUTPUT_VALUE
from {{ref('stg_btc')}} rf,
lateral flatten(input => OUTPUTS) t
where t.VALUE:address::STRING IS NOT NULL

{% if is_incremental() %}

and rf.BLOCK_TIMESTAMP >= (select max(BLOCK_TIMESTAMP) from {{ this }} )

{% endif %}
)

select
HASH_KEY,
BLOCK_NUMBER,
BLOCK_TIMESTAMP,
IS_COINBASE,
OUTPUT_address,
OUTPUT_VALUE
from flattened_outputs