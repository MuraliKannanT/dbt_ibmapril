select

s.SUPPLIER_NAME,
p.NAME as PART_NAME,    
-- Total inventory value
    (ps.available_quantity * ps.cost)
        AS INVENTORY_VALUE_USD,
   {{ usd_eur('ps.available_quantity * ps.cost') }}
        AS INVENTORY_VALUE_EUR,
    -- Margin estimate
    (p.retail_price - ps.cost)
        AS UNIT_MARGIN,

    -- Margin %
    ROUND(
        ((p.retail_price - ps.cost)
            / NULLIF(p.retail_price, 0)) * 100,
        2
    ) AS MARGIN_PERCENT,

    -- Inventory category
    CASE
        WHEN ps.available_quantity >= 8000 THEN 'HIGH'
        WHEN ps.available_quantity >= 3000 THEN 'MEDIUM'
        ELSE 'LOW'
    END AS INVENTORY_LEVEL,

    -- Supplier financial category
    CASE
        WHEN s.account_balance > 5000 THEN 'PREMIUM'
        WHEN s.account_balance > 0 THEN 'STANDARD'
        ELSE 'RISK'
    END AS SUPPLIER_FINANCIAL_HEALTH,

    CASE
        WHEN s.phone_number IS NULL
          OR s.supplier_address IS NULL
        THEN FALSE
        ELSE TRUE
    END AS SUPPLIER_DATA_STATUS,

    -- Margin anomaly check
    CASE
        WHEN ps.cost > p.retail_price
        THEN FALSE
        ELSE TRUE
    END AS NORMAL_MARGIN_STATUS

from {{ ref('stg_parts') }} p
join {{ ref('stg_part_supps') }} ps on p.part_id = ps.part_id
join {{ ref('stg_suppliers') }} s on ps.supplier_id = s.supplier_id
limit 100
