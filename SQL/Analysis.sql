Use CryptoDB;
Select * from dbo.crypto_live_prices;

Select Count(*) Total_Records
From dbo.crypto_live_prices;

Use CryptoDB;
Select Count(*) as total_rows,
Sum(Case 
      When coin_id is null or symbol is null or current_price_inr is null Then 1 
      Else 0 
    End) as critical_nulls,
Sum(Case 
        When current_price_inr <= 0 or market_cap_inr <= 0 Then 1 
        Else 0 
    End) as invalid_zero_or_negative,
Sum(Case 
       When high_24h_inr < low_24h_inr Then 1 
       Else 0 
    End) as invalid_high_low_range,
Sum(Case 
       When total_volume_inr is null or price_change_24h_pct is null Then 1 
       Else 0 
    End) as metric_nulls
From crypto_live_prices;
Go

-- 1. Latest Snapshot View
Create or alter view vw_latest_crypto_snapshot as
With RankedData 
as 
(
Select 
        Lower(Trim(coin_id)) as coin_id,
        Upper(Trim(symbol)) as symbol,
        Trim(coin_name) as coin_name,
        current_price_inr,
        Coalesce(market_cap_inr, 0) as market_cap_inr,
        Coalesce(total_volume_inr, Max(total_volume_inr) over(Partition by coin_id order by fetched_at Rows between unbounded preceding and 1 preceding), 0) as total_volume_inr,
        Coalesce(price_change_24h_pct, Max(price_change_24h_pct) over(Partition by coin_id order by fetched_at Rows between unbounded preceding and 1 preceding), 0) as price_change_24h_pct,
        Coalesce(high_24h_inr, current_price_inr) as high_24h_inr,
        Coalesce(low_24h_inr, current_price_inr) as low_24h_inr,
        fetched_at,
        Row_number() over(Partition by coin_id order by fetched_at desc, record_id desc) as rn
    From crypto_live_prices
    Where current_price_inr > 0
)
Select coin_id, symbol, coin_name, current_price_inr, market_cap_inr,
total_volume_inr, price_change_24h_pct, high_24h_inr, low_24h_inr, fetched_at
From RankedData
Where rn = 1;
Go

-- 2. Real-Time Trend View
Create or alter view vw_crypto_realtime_analytics as
Select 
    record_id,
    Lower(Trim(coin_id)) as coin_id,
    Upper(Trim(symbol)) as symbol,
    Trim(coin_name) as coin_name,
    current_price_inr,
    Coalesce(total_volume_inr, Max(total_volume_inr) over(Partition by coin_id order by fetched_at Rows between unbounded preceding and 1 preceding), 0) as total_volume_inr,
    Coalesce(price_change_24h_pct, Max(price_change_24h_pct) over(Partition by coin_id order by fetched_at Rows between unbounded preceding and 1 preceding), 0) as price_change_24h_pct,
    fetched_at,
    Cast(Avg(current_price_inr) over(Partition by coin_id order by fetched_at Rows between 4 preceding and current row) as Decimal(18, 2)) as moving_avg_5_ticks,
    Round(((high_24h_inr - low_24h_inr) / Nullif(low_24h_inr, 0)) * 100, 2) as volatility_24h_pct
From crypto_live_prices
Where current_price_inr > 0;
Go

Select * from vw_latest_crypto_snapshot;
select * from vw_crypto_realtime_analytics;