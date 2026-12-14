# Key Business Insights & Recommendations

## Enterprise E-Commerce Database & Business Analytics

This report summarizes key findings from the analysis of the Brazilian Olist E-Commerce dataset using PostgreSQL.

The objective is to translate analytical results into meaningful business observations and practical recommendations.

---

## 1. Overall Business Performance

| KPI | Result |
|---|---:|
| Total Orders | 99,441 |
| Delivered Orders | 96,478 |
| Delivered Rate | 97.02% |
| Canceled Orders | 625 |
| Total Order Items | 112,650 |
| Product Revenue | $13,591,643.70 |
| Freight Value | $2,251,909.54 |
| Combined Product Revenue + Freight | $15,843,553.24 |
| Unique Customers | 96,096 |
| Average Review Score | 4.09 / 5 |

**Insight:** The dataset records substantial e-commerce activity, with approximately 97% of orders marked as delivered.

**Recommendation:** Monitor delivery exceptions, cancellations, and customer satisfaction together to identify operational improvement opportunities.

## 2. Geographic Revenue Concentration

São Paulo generated approximately $5.20 million in product revenue, representing 38.28% of total product revenue.

The top three states — São Paulo, Rio de Janeiro, and Minas Gerais — contributed approximately 63.36% of product revenue.

**Insight:** Revenue is geographically concentrated in a small number of states.

**Recommendation:** Evaluate regional marketing and logistics opportunities while maintaining service quality in the largest revenue-generating markets.

## 3. Product Category Performance

Health & Beauty was the highest-revenue category.

| Category | Product Revenue |
|---|---:|
| Health & Beauty | $1,258,681.34 |
| Watches & Gifts | $1,205,005.68 |
| Bed, Bath & Table | $1,036,988.68 |

**Insight:** These categories are major contributors to product revenue.

**Recommendation:** Review inventory availability, product assortment, and category-level customer demand to identify opportunities for growth.

## 4. Payment Method Analysis

Credit cards accounted for approximately 78.34% of recorded payment value, while boleto accounted for approximately 17.92%.

**Insight:** Credit cards represent the dominant recorded payment method.

**Recommendation:** Maintain a reliable card payment experience and investigate payment failure and abandonment patterns before changing payment options.

## 5. Customer Retention

The complete order population contained 2,997 repeat customers among 96,096 unique customers.

The item-bearing-order customer analysis identified 2,913 repeat customers among 95,420 customers.

**Insight:** The two repeat-customer figures use different populations. The difference is caused by customers whose multiple orders do not all contain item records.

**Recommendation:** Use consistent customer and order definitions when monitoring retention. Consider targeted retention campaigns for customers who have not returned.

## 6. Delivery Performance

For delivered orders with both purchase and delivery timestamps available, average delivery time was approximately 12.56 days.

The average recorded delivery was 11.18 days earlier than the estimated delivery date.

**Insight:** Recorded deliveries were generally earlier than estimated dates, but the dataset also contains timestamp anomalies and missing dates.

**Recommendation:** Investigate delayed deliveries and timestamp inconsistencies separately. Avoid attributing every delay directly to sellers.

## 7. Customer Review Analysis

| Review Metric | Result |
|---|---:|
| Total Review Records | 99,224 |
| Average Review Score | 4.09 / 5 |
| Positive Reviews (4–5) | 77.07% |
| Negative Reviews (1–2) | 14.69% |

**Insight:** Most review records are positive, but a meaningful share of customers submitted low scores.

**Recommendation:** Investigate low-rated orders alongside delivery performance, product categories, and seller-level metrics to identify recurring service issues.

## 8. Freight Cost Analysis

Total recorded freight value was approximately $2.25 million, equal to 16.57% of product revenue.

Freight represented approximately 14.21% of combined product revenue and freight value.

**Insight:** Freight is a meaningful component of the transaction value.

**Recommendation:** Evaluate freight costs by region, product category, and order characteristics before considering shipping policy changes.

---

## Analytical Limitations

- Product revenue is based on `order_items.price`.
- Freight is analyzed separately from product revenue.
- Product cost data is unavailable; therefore, profit and gross margin cannot be calculated.
- Results are descriptive and do not establish causation.
- Customer geography reflects source customer address fields.
- Historical customer segmentation is based on the available dataset period.
- Delivery metrics are subject to missing and inconsistent source timestamps.
- Recommendations are opportunities for further investigation, not guaranteed outcomes.

## Conclusion

This project demonstrates how a relational PostgreSQL database can support end-to-end e-commerce analytics, from data quality validation and database design to business performance analysis.

The findings highlight revenue concentration, category performance, payment preferences, customer retention, delivery operations, and customer satisfaction.

The resulting analytical framework can support more informed operational and commercial decisions.

---

**Project:** Enterprise E-Commerce Database & Business Analytics
**Database:** PostgreSQL
**Dataset:** Brazilian Olist E-Commerce Public Dataset