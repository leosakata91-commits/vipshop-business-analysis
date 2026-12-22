# 唯品会经营分析｜订单减少，经营利润为何增长？

**2024 Q1 至 2026 Q3　·　7 份官方业绩公告　·　Python / SQLite / JavaScript**

2026 年前三季度，唯品会的线上净订单量同比下降 **3.76%**，净营收下降 **2.35%**，经营利润却增长 **1.72%**。其中，股权激励费用同比减少约 4.51 亿元，超过了经营利润 0.90 亿元的增量。按公司口径加回这笔费用后，非 GAAP 经营利润同比**下降 5.44%**。

[下载项目 ZIP](https://github.com/leosakata91-commits/vipshop-business-analysis/archive/refs/heads/main.zip) 后解压，双击 **reports/index.html**。看板可离线切换 4 个分析期间和 7 个指标。下图为默认视图。

![唯品会前三季度经营看板，含订单同比、费用拆解及股权激励调整](reports/overview.png)

## 01　订单减少集中在哪一季？

| 期间 | 2025 年（万单） | 2026 年（万单） | 变化（万单） | 同比 |
|---|---:|---:|---:|---:|
| 一季度 | 16,720 | 17,260 | +540 | +3.23% |
| 二季度 | 19,300 | 18,240 | −1,060 | −5.49% |
| 三季度 | 16,640 | 15,180 | −1,460 | −8.77% |
| **前三季度** | **52,660** | **50,680** | **−1,980** | **−3.76%** |

三季度的减量最大。若解释前三季度合计少了多少单，一季度增量会抵消部分下降，三季度占净减量的 **73.74%**（1,460 ÷ 1,980）。若只想在下滑的季度之间分配排查资源，分母应为 1,060 + 1,460，三季度占 **57.94%**。[查看 SQL 输出](reports/attribution.csv)

建议先核查三季度线上渠道的下单量与退货量。公司披露的订单数已扣除退货，仅靠该指标无法区分需求走弱与退货增加。若取得明细，可按渠道统一统计支付订单、对应退货单、去重买家数及复购买家数，再做同比。

## 02　为什么 GMV 和净营收方向不同？

前三季度 GMV 由约 1,468.8 亿元增至 1,497.0 亿元（+1.92%），净营收由 734.46 亿元降至 717.23 亿元（−2.35%）。从合并利润表可以确认，商品收入减少 **19.77 亿元**，其他收入增加 **2.54 亿元**，合计净营收减少 **17.23 亿元**。

| 指标 | 披露范围 | 使用限制 |
|---|---|---|
| GMV | 线上和线下，包括已退货交易，排除发货前取消的订单 | 不用 GMV 除以线上净订单计算单均实付 |
| 订单量 | 含第三方平台店铺的线上订单，扣除退货，不含线下 | 无法直接拆分支付订单与退货 |
| 活跃客户 | 自有 App、网站、微信小程序的购买会员 | 跨季可能重复，不能加总成人数，也不直接用全渠道线上订单除以该人数 |
| 净营收 | 商品收入与其他收入合计 | 其他收入还含广告、租赁等，不能从 GMV 与净营收差额推断退货额 |

2026 Q3 公告显示，杉杉奥莱 GMV 同比增长 11.7%，集团 GMV 同比约降 2.09%。这说明渠道方向存在差异。缺少各渠道可比基期权重，无法据此量化线上 GMV 的降幅。

## 03　经营利润增长能否说明主营表现改善？

| 前三季度变化 | 对经营利润的影响（亿元） |
|---|---:|
| 毛利减少 | −1.17585 |
| 履约费用增加 | −1.33364 |
| 营销费用增加 | −0.99905 |
| 技术与内容费用增加 | −1.03883 |
| 一般及行政费用减少 | +4.04484 |
| 其他经营收益增加 | +1.40430 |
| **经营利润净增加** | **+0.90177** |

经营利润率从 7.13% 上升至 7.43%。主要正向项目是一般及行政费用下降、其他经营收益上升。公司在二季度公告中提到，上年同期杉杉奥莱股权激励费用较高，影响了行政费用比较基数。

再看公司披露的调节表。以下为另一个观察角度，**股权激励已包含在费用中，不能再作为上表的第七个贡献项**。

| 前三季度（亿元） | 2025 年 | 2026 年 | 同比变化额 |
|---|---:|---:|---:|
| 经营利润 | 52.37102 | 53.27279 | +0.90177 |
| 加回股权激励费用 | 13.94806 | 9.43564 | −4.51242 |
| 非 GAAP 经营利润 | 66.31908 | 62.70843 | −3.61065 |

两种口径的增速方向相反，因此应继续观察费用结构和盈利持续性。公司非 GAAP 指标仅作补充，股权激励具有经济成本。

**单独看二季度**，归母净利润同比约增 189%，同期经营利润下降 10.50%。公司披露商业 REIT 上市产生一次性投资收益 57.9 亿元。该收益在经营利润以下确认，且另有税费影响，不能直接从税后归母净利润中减去这笔税前收益。

## 04　复现与审计

使用 Python 3.10+、SQLite 3.25+。分析与看板生成只用 Python 标准库。在项目根目录运行以下命令。

~~~sh
python build.py
python -m unittest discover -s tests -v
~~~

运行后生成本地 vipshop.db、五张 CSV 和独立 HTML 看板。用 SQLite 客户端打开数据库，即可复算结论。

~~~sql
SELECT period, orders_delta_k / 10.0 AS change_wan,
       ROUND(100 * net_share, 2) AS pct_of_net,
       ROUND(100 * decline_share, 2) AS pct_of_declines
FROM attribution WHERE period LIKE '2026%' ORDER BY period;

SELECT period, ROUND(100 * operating_yoy, 2) AS reported_pct,
       ROUND(100 * adjusted_yoy, 2) AS adjusted_pct
FROM yoy JOIN reconciliation USING (period)
WHERE period LIKE '2026%' ORDER BY period;
~~~

| 入口 | 用途 |
|---|---|
| [原始数值](data/disclosures.csv) · [股权激励调节表](data/reconciliation.csv) · [数据字典](data/README.md) | 保留当期、同期和全年口径，按公告编号溯源 |
| [构建与检查](build.py) · [分析 SQL](sql/analysis.sql) | 归一单位、去重、同期比较、订单贡献及经营利润拆解 |
| [KPI](reports/kpi.csv) · [同比](reports/yoy.csv) · [非 GAAP 调节](reports/reconciliation.csv) | 逐期查看计算结果 |
| [核对记录](reports/audit.csv) · [单元测试](tests/test_pipeline.py) | 170 项数值核对，其中 150 项完全一致、20 项在披露精度容差内 |
| [离线看板源码](dashboard.tpl) · [浏览器测试](tests/check_dashboard.py) | 可选安装 Playwright 与 Chromium 后运行 python tests/check_dashboard.py，添加 --capture 可刷新预览 |

## 数据来源与边界

数据摘自唯品会投资者关系网站发布的未经审计业绩公告，最新一期发布日期为 2026 年 11 月 24 日。2024 年数据取自 2025 年对应公告的上年同期栏。数据随仓库保存，可离线复算，未接入自动更新服务。

- 2025 年公告　[2025 Q1](https://ir.vip.com/news-releases/news-release-details/vipshop-reports-unaudited-first-quarter-2025-financial-results/) · [2025 Q2](https://ir.vip.com/news-releases/news-release-details/vipshop-reports-unaudited-second-quarter-2025-financial-results/) · [2025 Q3](https://ir.vip.com/news-releases/news-release-details/vipshop-reports-unaudited-third-quarter-2025-financial-results/) · [2025 Q4](https://ir.vip.com/news-releases/news-release-details/vipshop-reports-unaudited-fourth-quarter-and-full-year-2025/)
- 2026 年公告　[2026 Q1](https://ir.vip.com/news-releases/news-release-details/vipshop-reports-unaudited-first-quarter-2026-financial-results) · [2026 Q2](https://ir.vip.com/news-releases/news-release-details/vipshop-reports-unaudited-second-quarter-2026-financial-results) · [2026 Q3](https://ir.vip.com/static-files/f4384a1b-6b35-496d-8307-3bf5c236daa8)

本项目为独立公开数据研究，未使用公司内部数据。财务变动拆解为会计恒等式，不能单独证明经营策略的因果效果。
