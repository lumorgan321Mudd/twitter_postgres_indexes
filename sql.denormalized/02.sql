SELECT
    tag,
    count(*) AS count
FROM (
    SELECT DISTINCT
        data->>'id' AS id_tweets,
        '#' || (hashtag->>'text') AS tag
    FROM tweets_jsonb
    CROSS JOIN LATERAL jsonb_array_elements(
        COALESCE(
            data->'extended_tweet'->'entities'->'hashtags',
            data->'entities'->'hashtags',
            '[]'::jsonb
        )
    ) AS hashtag
    WHERE COALESCE(
        data->'extended_tweet'->'entities'->'hashtags',
        data->'entities'->'hashtags',
        '[]'::jsonb
    ) @> '[{"text": "coronavirus"}]'::jsonb
) t
GROUP BY tag
ORDER BY count DESC, tag
LIMIT 1000;
