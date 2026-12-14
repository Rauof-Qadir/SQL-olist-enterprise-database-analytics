
WITH customer_revenue AS (

    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue

    FROM public.customers c

    JOIN public.orders o
        ON c.customer_id = o.customer_id

    JOIN public.order_items oi
        ON o.order_id = oi.order_id

    GROUP BY c.customer_unique_id
),

customer_cumulative AS (

    SELECT
        customer_unique_id,
        total_orders,
        total_revenue,

        SUM(total_revenue) OVER (
            ORDER BY total_revenue DESC, customer_unique_id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue,

        SUM(total_revenue) OVER () AS overall_revenue,

        ROW_NUMBER() OVER (
            ORDER BY total_revenue DESC, customer_unique_id
        ) AS customer_rank

    FROM customer_revenue
),

pareto_analysis AS (

    SELECT
        *,
        cumulative_revenue * 100.0 /
            overall_revenue AS cumulative_revenue_pct,

        customer_rank * 100.0 /
            COUNT(*) OVER () AS cumulative_customer_pct

    FROM customer_cumulative
),

cutoff AS (

    SELECT
        MIN(customer_rank) AS cutoff_rank

    FROM pareto_analysis

    WHERE cumulative_revenue_pct >= 80
)

SELECT
    p.customer_rank,
    p.customer_unique_id,
    p.total_orders,

    ROUND(p.total_revenue::numeric, 2)
        AS customer_revenue,

    ROUND(p.cumulative_revenue::numeric, 2)
        AS cumulative_revenue,

    ROUND(p.cumulative_revenue_pct::numeric, 2)
        AS cumulative_revenue_pct,

    ROUND(p.cumulative_customer_pct::numeric, 2)
        AS cumulative_customer_pct

FROM pareto_analysis p

CROSS JOIN cutoff c

WHERE p.customer_rank <= c.cutoff_rank

ORDER BY p.customer_rank;
