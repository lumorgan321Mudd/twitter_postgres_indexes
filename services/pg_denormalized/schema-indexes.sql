CREATE INDEX tweets_jsonb_search_idx
ON tweets_jsonb USING gin (
    (
        COALESCE(
            data->'extended_tweet'->'entities'->'hashtags',
            data->'entities'->'hashtags',
            '[]'::jsonb
        )
    ) jsonb_path_ops,
    to_tsvector(
        'english',
        COALESCE(
            data->'extended_tweet'->>'full_text',
            data->>'text'
        )
    )
);
