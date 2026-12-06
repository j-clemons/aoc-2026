{{ config(static_analysis = 'baseline') }}
with recursive raw as (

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

final (iter, id, value) as (
    select
        0 as iter,
        row_number() over () as id,
        {{ value_to_action("action", "value", 0) }} as value

    from button_action

    union distinct

    select
        a.iter + 1,
        a.id,
        if(
            ({{ value_to_action("b.action", "b.value", "a.value") }} / 10000)
            < 1,
            {{ value_to_action("b.action", "b.value", "a.value") }},
            a.value
        ) as value

    from final as a
    cross join button_action as b

    where a.iter < 200
)

select sum(distinct value) as val
from final
