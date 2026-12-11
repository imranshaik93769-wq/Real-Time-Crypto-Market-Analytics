Create database CryptoDB;
Go

Use CryptoDB;
Go

IF NOT EXISTS (
    SELECT * 
    FROM sys.tables 
    WHERE name = 'crypto_live_prices'
)
Begin
    Create table crypto_live_prices (
    record_id Int identity(1,1) primary key,
    coin_id Varchar(50),
    symbol Varchar(15),
    coin_name Varchar(100),
    current_price_inr Decimal(18, 2),
    market_cap_inr Bigint,
    total_volume_inr Bigint,
    price_change_24h_pct Decimal(10, 4),
    high_24h_inr Decimal(18, 2),
    low_24h_inr Decimal(18, 2),
    fetched_at Datetime default getdate()
    );
End;
Go

