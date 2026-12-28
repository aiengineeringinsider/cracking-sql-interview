-- near-duplicate prompts: normalize, keep the earliest, report what was dropped
WITH normalized AS (
  SELECT example_id, prompt, expected, added_at,
         trim(regexp_replace(lower(prompt), '[^a-z0-9]+', ' ', 'g')) AS prompt_key
  FROM lab.eval_examples
), ranked AS (
  SELECT *,
         ROW_NUMBER() OVER (PARTITION BY prompt_key ORDER BY added_at, example_id) AS rn,
         DENSE_RANK() OVER (PARTITION BY prompt_key ORDER BY expected)
       + DENSE_RANK() OVER (PARTITION BY prompt_key ORDER BY expected DESC) - 1   AS answers
  FROM normalized
)
SELECT example_id, prompt_key, expected, rn = 1 AS keep, answers
FROM ranked
ORDER BY prompt_key, rn;
