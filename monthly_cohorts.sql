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
monthly_cohorts AS (
    SELECT
        DATE_TRUNC('month', first_purchase)::date AS cohort_month,
        COUNT(*) AS buyers,
        COUNT(*) FILTER (
            WHERE second_purchase <= first_purchase + INTERVAL '90 days'
        ) AS repeat_buyers_90d
    FROM first_two
    GROUP BY DATE_TRUNC('month', first_purchase)::date
)
SELECT
    cohort_month,
    buyers,
    repeat_buyers_90d,
    ROUND(100.0 * repeat_buyers_90d / buyers, 2) AS repeat_rate_90d_pct
FROM monthly_cohorts
WHERE cohort_month + INTERVAL '1 month' + INTERVAL '90 days'
      <= (SELECT MAX(purchased_at) FROM purchases)
ORDER BY cohort_month;