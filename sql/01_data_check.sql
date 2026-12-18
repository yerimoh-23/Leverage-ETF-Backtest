-- =============================================================
-- 01_data_check.sql
-- Validate data loaded into SQLite (leverage_analysis.db)
-- Table: prices (date, pair_name, ticker_type, close)
--   ticker_type: 'original' | 'leverage'
-- =============================================================

-- 1) Row count and date range for each pair and ticker type
SELECT
    pair_name,
    ticker_type,
    COUNT(*)    AS 행수,
    MIN(date)   AS 시작일,
    MAX(date)   AS 종료일
FROM prices
GROUP BY pair_name, ticker_type
ORDER BY pair_name, ticker_type;

-- 2) Last 10 trading days: original vs leverage close prices (S&P500_2x)
SELECT
    o.date,
    o.close   AS original_price,
    l.close   AS leverage_price
FROM prices o
JOIN prices l
    ON  o.date      = l.date
    AND o.pair_name = l.pair_name
WHERE o.pair_name   = 'S&P500_2x'
  AND o.ticker_type = 'original'
  AND l.ticker_type = 'leverage'
ORDER BY o.date DESC
LIMIT 10;