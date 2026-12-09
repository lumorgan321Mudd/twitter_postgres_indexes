SELECT
    tag,
    count(*) AS count
FROM (
    SELECT DISTINCT
        data->>'id' AS id_tweets,
        tag
    FROM tweets_jsonb
    CROSS JOIN LATERAL (
        SELECT '#' || (hashtag->>'text') AS tag
        FROM jsonb_array_elements(
            COALESCE(
                data->'extended_tweet'->'entities'->'hashtags',
                data->'entities'->'hashtags',
                '[]'::jsonb
            )
        ) AS hashtag

        UNION ALL

        SELECT '$' || (symbol->>'text') AS tag
        FROM jsonb_array_elements(
            COALESCE(
                data->'extended_tweet'->'entities'->'symbols',
                data->'entities'->'symbols',
                '[]'::jsonb
            )
        ) AS symbol
    ) AS tags
    WHERE to_tsvector(
        'english',
        COALESCE(
            data->'extended_tweet'->>'full_text',
            data->>'text'
        )
    ) @@ to_tsquery('english', 'coronavirus')
    AND data->>'lang' = 'en'
) t
GROUP BY tag
ORDER BY count DESC, tag
LIMIT 1000;
