-- a: action
-- av: action value
-- iv: input value (existing)
{% macro value_to_action(a, av, iv) %}

    case 
    when {{ a }} = '*' then {{ av }}[1] * {{ iv }}
    when {{ a }} = '/' then floor({{ iv }} / {{ av }}[1])::BIGINT
    when {{ a }} = 'replace'
        then replace({{ iv }}::VARCHAR, {{ av }}[1]::VARCHAR, {{ av }}[2]::VARCHAR)::BIGINT
    when {{ a }} = 'octal'
        then format('{:o}', {{ iv }})::BIGINT
    when {{ a }} = 'bksp'
        then if(
            length({{ iv }}::VARCHAR) = 1,
            0,
            ({{ iv }}::VARCHAR)[:length({{ iv }}::VARCHAR)-1]::BIGINT
            )
    when {{ a }} = 'append'
        then ({{ iv }}::VARCHAR || {{ av }}[1]::VARCHAR)::BIGINT
    end

{% endmacro %}
