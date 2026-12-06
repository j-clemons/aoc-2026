{{ config(static_analysis = 'baseline') }}
with raw as (

    select
        unnest(string_split(
            replace(replace(col, '[', ''), ']', ''),
            ' '
        )) as button
    from {{ ref('_05') }}

),

button_action as (

    select
        button,
        unnest(
            case
                when
                    left(button, 1) = '*'
                    then { 'action': '*', 'value': [button[2:]::BIGINT] }
                when
                    left(button, 1) = '/'
                    then { 'action': '/', 'value': [button[2:]::BIGINT] }
                when contains(button, '->')
                    then {
                        'action': 'replace',
                        'value': [x::BIGINT for x in string_split(button, '->')]
                    }
                when button = 'oct' then { 'action': 'octal', 'value': null }
                when button = 'bksp' then { 'action': 'bksp', 'value': null }
                else { 'action': 'append', 'value': [button::BIGINT] }
            end
        ) as act_val

    from raw

),

final as (
    select
        a1.button,
        a2.button,
        a3.button,
        {{ value_to_action("a1.action", "a1.value", 0) }} as val1,
        {{ value_to_action("a2.action", "a2.value", "val1") }} as val2,
        {{ value_to_action("a3.action", "a3.value", "val2") }} as val3
    from button_action as a1
    cross join button_action as a2
    cross join button_action as a3
)

select sum(distinct val3) as val
from final
