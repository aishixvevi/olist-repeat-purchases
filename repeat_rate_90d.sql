WITH purchases AS (
    SELECT
        c.customer_unique_id,
        o.order_purchase_timestamp AS purchased_at,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp, o.order_id
        ) AS purchase_no
    FROM public.orders AS o
    JOIN public.customers AS c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp IS NOT NULL
),
first_two AS (
    SELECT
        customer_unique_id,
        MIN(purchased_at) FILTER (WHERE purchase_no = 1) AS first_purchase,
        MIN(purchased_at) FILTER (WHERE purchase_no = 2) AS second_purchase
    FROM purchases
    GROUP BY customer_unique_id
),
eligible_buyers AS (
    SELECT *
    FROM first_two
    WHERE first_purchase + INTERVAL '90 days'
          <= (SELECT MAX(purchased_at) FROM purchases)
)
SELECT
    COUNT(*) AS eligible_buyers,
    COUNT(*) FILTER (
        WHERE second_purchase <= first_purchase + INTERVAL '90 days'
    ) AS repeat_buyers_90d,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE second_purchase <= first_purchase + INTERVAL '90 days'
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS repeat_rate_90d_pct
FROM eligible_buyers;