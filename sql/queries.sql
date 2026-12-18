# SQL query to check the data

# check the number of rows and the date range for each pair and ticker type
query = """
    SELECT 
        pair_name,
        ticker_type,
        COUNT(*)    AS 행수,
        MIN(date)   AS 시작일,
        MAX(date)   AS 종료일
    FROM prices
    GROUP BY pair_name, ticker_type
    ORDER BY pair_name, ticker_type
"""

result = pd.read_sql(query, conn)
print(result.to_string(index=False))
  pair_name ticker_type   행수        시작일        종료일
    Bond_3x    leverage 4143 2010-01-04 2026-06-24
    Bond_3x    original 4143 2010-01-04 2026-06-24
  Energy_2x    leverage 4143 2010-01-04 2026-06-24
  Energy_2x    original 4143 2010-01-04 2026-06-24
    Gold_2x    leverage 4143 2010-01-04 2026-06-24
    Gold_2x    original 4143 2010-01-04 2026-06-24
  NASDAQ_2x    leverage 4143 2010-01-04 2026-06-24
  NASDAQ_2x    original 4143 2010-01-04 2026-06-24
  NASDAQ_3x    leverage 4116 2010-02-11 2026-06-24
  NASDAQ_3x    original 4116 2010-02-11 2026-06-24
  S&P500_2x    leverage 4143 2010-01-04 2026-06-24
  S&P500_2x    original 4143 2010-01-04 2026-06-24
  S&P500_3x    leverage 4143 2010-01-04 2026-06-24
  S&P500_3x    original 4143 2010-01-04 2026-06-24
SmallCap_2x    leverage 4143 2010-01-04 2026-06-24
SmallCap_2x    original 4143 2010-01-04 2026-06-24
    Tech_3x    leverage 4143 2010-01-04 2026-06-24
    Tech_3x    original 4143 2010-01-04 2026-06-24
VIX_related    leverage 3701 2011-10-04 2026-06-24
VIX_related    original 3701 2011-10-04 2026-06-24
# check the last 10 rows of the original and leverage prices for S&P500_2x
query = """
    SELECT
        o.date,
        o.close   AS original_price,
        l.close   AS leverage_price
    FROM prices o
    JOIN prices l
        ON o.date = l.date
        AND o.pair_name = l.pair_name
    WHERE o.pair_name   = 'S&P500_2x'
      AND o.ticker_type = 'original'
      AND l.ticker_type = 'leverage'
    ORDER BY o.date DESC
    LIMIT 10
"""

result = pd.read_sql(query, conn)
print(result.to_string(index=False))
      date  original_price  leverage_price
2026-06-24      733.239990       65.059998
2026-06-23      733.580017       65.152000
2026-06-22      744.390015       67.068230
2026-06-18      746.739990       67.477432
2026-06-17      739.056030       66.219902
2026-06-16      748.401978       67.906586
2026-06-15      752.890381       68.685059
2026-06-12      739.843994       66.379585
2026-06-11      735.864258       65.700920
2026-06-10      723.565918       63.545155
# SQL로 누적 수익률 계산
# 첫날 가격 대비 현재 가격이 몇 배가 됐는지

query = """
    WITH first_price AS (
        SELECT
            pair_name,
            ticker_type,
            MIN(date) AS first_date
        FROM prices
        GROUP BY pair_name, ticker_type
    ),
    start_price AS (
        SELECT p.pair_name, p.ticker_type, p.close AS start_close
        FROM prices p
        JOIN first_price f
          ON p.pair_name   = f.pair_name
         AND p.ticker_type = f.ticker_type
         AND p.date        = f.first_date
    ),
    end_price AS (
        SELECT pair_name, ticker_type, close AS end_close
        FROM prices
        WHERE date = (SELECT MAX(date) FROM prices)
    )
    SELECT
        s.pair_name,
        s.ticker_type,
        ROUND(s.start_close, 2)                          AS 시작가,
        ROUND(e.end_close, 2)                            AS 종료가,
        ROUND((e.end_close / s.start_close - 1) * 100, 1) AS 누적수익률_pct
    FROM start_price s
    JOIN end_price e
      ON s.pair_name   = e.pair_name
     AND s.ticker_type = e.ticker_type
    ORDER BY s.pair_name, s.ticker_type
"""

result = pd.read_sql(query, conn)
print(result.to_string(index=False))