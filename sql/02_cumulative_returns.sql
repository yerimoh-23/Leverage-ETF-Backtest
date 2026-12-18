-- =============================================================
-- 02_cumulative_returns.sql
-- Cumulative return per pair and ticker type
-- (last close / first close - 1) * 100
-- =============================================================

WITH first_price AS (
    -- first trading date for each pair and ticker type
    SELECT
        pair_name,
        ticker_type,
        MIN(date) AS first_date
    FROM prices
    GROUP BY pair_name, ticker_type
),
start_price AS (
    -- close price on the first trading date
    SELECT p.pair_name, p.ticker_type, p.close AS start_close
    FROM prices p
    JOIN first_price f
      ON  p.pair_name   = f.pair_name
      AND p.ticker_type = f.ticker_type
      AND p.date        = f.first_date
),
end_price AS (
    -- close price on the latest date in the table
    -- note: assumes all tickers share the same last trading date
    SELECT pair_name, ticker_type, close AS end_close
    FROM prices
    WHERE date = (SELECT MAX(date) FROM prices)
)
SELECT
    s.pair_name,
    s.ticker_type,
    ROUND(s.start_close, 2)                           AS 시작가,
    ROUND(e.end_close, 2)                             AS 종료가,
    ROUND((e.end_close / s.start_close - 1) * 100, 1) AS 누적수익률_pct
FROM start_price s
JOIN end_price e
  ON  s.pair_name   = e.pair_name
  AND s.ticker_type = e.ticker_type
ORDER BY s.pair_name, s.ticker_type;