USE hdo_ads;


SELECT province_name, SUM(order_count) , SUM(order_user_count), SUM(order_total_amount)
FROM ads_trade_stats_by_province
WHERE dt BETWEEN '2026-04-20' AND '2026-04-26'
  AND province_name = '西藏'
GROUP BY province_name;





