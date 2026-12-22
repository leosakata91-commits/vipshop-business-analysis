-- 以首次披露的当期值优先。2024 年没有当期来源时采用 2025 年的同期列。
CREATE VIEW quarters AS
WITH ranked AS (
  SELECT *, ROW_NUMBER() OVER (
    PARTITION BY period ORDER BY (source = period) DESC, source
  ) AS rn
  FROM raw WHERE substr(period,5,1) = 'Q'
)
SELECT period,source,orders_k,customers_k,gmv_m,product,other_revenue,revenue,
       cost,gross,fulfillment,marketing,technology,admin,opex,other_operating,
       operating,attributable
FROM ranked WHERE rn=1;

-- 前三季度使用同一季节范围。单季活跃客户存在重叠，不生成累计人数。
CREATE VIEW periods AS
SELECT * FROM quarters
UNION ALL
SELECT substr(period,1,4)||'9M', group_concat(source), SUM(orders_k),NULL,
       SUM(gmv_m),SUM(product),SUM(other_revenue),SUM(revenue),SUM(cost),
       SUM(gross),SUM(fulfillment),SUM(marketing),SUM(technology),SUM(admin),
       SUM(opex),SUM(other_operating),SUM(operating),SUM(attributable)
FROM (SELECT * FROM quarters WHERE substr(period,6,1) IN ('1','2','3') ORDER BY period)
GROUP BY substr(period,1,4) HAVING COUNT(*)=3;

CREATE VIEW kpi AS
SELECT *, 1.0*gross/revenue AS gross_margin,
       1.0*operating/revenue AS operating_margin,
       1.0*opex/revenue AS opex_rate
FROM periods;

-- 按自然年与期间键自连接，不会因缺季度而错位。
CREATE VIEW yoy AS
SELECT a.period, b.period AS prior,
       a.orders_k-b.orders_k AS orders_delta_k,
       1.0*a.orders_k/b.orders_k-1 AS orders_yoy,
       1.0*a.customers_k/b.customers_k-1 AS customers_yoy,
       1.0*a.gmv_m/b.gmv_m-1 AS gmv_yoy,
       1.0*a.revenue/b.revenue-1 AS revenue_yoy,
       1.0*a.gross/b.gross-1 AS gross_yoy,
       1.0*a.operating/NULLIF(b.operating,0)-1 AS operating_yoy,
       1.0*a.attributable/NULLIF(b.attributable,0)-1 AS attributable_yoy,
       100*(a.gross_margin-b.gross_margin) AS gross_margin_pp,
       100*(a.operating_margin-b.operating_margin) AS operating_margin_pp,
       a.product-b.product AS product_delta,
       a.other_revenue-b.other_revenue AS other_revenue_delta,
       a.revenue-b.revenue AS revenue_delta,
       a.gross-b.gross AS gross_delta,
       b.fulfillment-a.fulfillment AS fulfillment_effect,
       b.marketing-a.marketing AS marketing_effect,
       b.technology-a.technology AS technology_effect,
       b.admin-a.admin AS admin_effect,
       a.other_operating-b.other_operating AS other_operating_delta,
       a.operating-b.operating AS operating_delta
FROM kpi a JOIN kpi b
  ON substr(a.period,5)=substr(b.period,5)
 AND CAST(substr(a.period,1,4) AS INTEGER)=CAST(substr(b.period,1,4) AS INTEGER)+1;

-- 净变化贡献保留符号。另算只在减少的季度中所占份额，避免误读。
CREATE VIEW attribution AS
WITH deltas AS (
 SELECT period, orders_delta_k,
        SUM(orders_delta_k) OVER yr AS net_k,
        SUM(MIN(orders_delta_k,0)) OVER yr AS losses_k
 FROM yoy WHERE substr(period,5) IN ('Q1','Q2','Q3')
 WINDOW yr AS (PARTITION BY substr(period,1,4))
)
SELECT *, 1.0*orders_delta_k/NULLIF(net_k,0) AS net_share,
       1.0*MIN(orders_delta_k,0)/NULLIF(losses_k,0) AS decline_share
FROM deltas;

-- 单列公司非 GAAP 调节表，以免和合并利润表中的费用重复计入。
CREATE VIEW reconciliation AS
WITH amounts AS (
 SELECT period,sbc,adjusted FROM adjustments
 UNION ALL
 SELECT substr(period,1,4)||'9M',SUM(sbc),SUM(adjusted)
 FROM adjustments GROUP BY substr(period,1,4) HAVING COUNT(*)=3
)
SELECT period,operating,sbc,adjusted,
       1.0*adjusted/LAG(adjusted) OVER same_period-1 AS adjusted_yoy
FROM amounts JOIN kpi USING(period)
WINDOW same_period AS (PARTITION BY substr(period,5) ORDER BY period);
