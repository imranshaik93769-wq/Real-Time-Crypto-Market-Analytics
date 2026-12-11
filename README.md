# Real-Time Cryptocurrency Market Analytics

## Aim
To track live cryptocurrency prices, trading volume, and 24-hour market volatility in Indian Rupees (INR) by automating real-time data collection and live dashboard reporting.

## Tools & Technologies Used
- Python (`requests`, `pyodbc`)
- SQL Server (`CryptoDB`, T-SQL Views, Window Functions)
- Power BI (DirectQuery, DAX Measures, Conditional Formatting)

## Workflow (Start to End)
1. **Extract & Load (Python):** Polled the CoinGecko Markets API every 30 seconds to fetch live INR market metrics and inserted the raw records into SQL Server (`crypto_live_prices`) using `pyodbc`.
2. **Transform (SQL Server Views):** Created two views instead of stored procedures to maintain DirectQuery folding:
   - `vw_latest_crypto_snapshot`: Filtered the latest price row per coin using `ROW_NUMBER()` and handled null values with `COALESCE`.
   - `vw_crypto_realtime_analytics`: Calculated a 5-tick moving average and 24-hour volatility percentage.
3. **Visualize & Conclude (Power BI DirectQuery):** Connected Power BI directly to both SQL views in DirectQuery mode and built custom DAX measures for Total Market Cap, Total 24h Volume, Top Gainer Coin, and dynamic green/red `Avg 24h Change %` alerts alongside trend and volatility visuals.

4. ![Live Cryptocurrency Market Tracker Dashboard](images/dashboard_preview.png.png)

## Project Files
- `python/extraction.ipynb`: Live API ingestion script.
- `sql/DDL For Table.sql`: Database and table setup.
- `sql/Analysis.sql`: Data validation checks and SQL views.
- `powerbi/Crypto_Dashboard.pbix`: Final Power BI report.
- `images/dashboard_preview.png`: Dashboard screenshot.
