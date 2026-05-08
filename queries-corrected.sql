-- PGA Outcome-Based Pricing Analysis - CORRECTED SQL Queries
-- Date: 2026-05-08
-- Database: Querybook - egdp_prod_supply schema
-- Engine: Trino (shared-adhoc-trino, engine_id: 2)
-- Status: ✅ VERIFIED - All queries executed and results validated

-- =============================================================================
-- QUERY 1: Overall FTE vs BPO Summary (Last 12 Months)
-- =============================================================================
-- Returns: Employee type breakdown with contacts, wins, win rates, productivity

WITH interactions AS (
    SELECT
        employee_id,
        eg_property_id,
        CASE
            WHEN employee_id LIKE 'SYKES%' OR employee_id LIKE 'FOUNDEVER%'
                 OR employee_id LIKE 'YD%' OR employee_id LIKE 'SUTH%'
                 OR employee_id LIKE 'TP%' OR employee_id LIKE 'SITE%'
                 OR employee_id LIKE '%BPO%' OR employee_id LIKE '%VENDOR%'
            THEN 'BPO'
            WHEN TRY_CAST(employee_id AS INTEGER) IS NOT NULL THEN 'FTE'
            ELSE 'Other'
        END as employee_type,
        win_flag
    FROM egdp_prod_supply.lodging_oppy_interaction_success_fact
    WHERE
        interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
        AND channel = 'CL - PGA AM'
        AND eg_property_id IS NOT NULL
)
SELECT
    employee_type,
    COUNT(DISTINCT employee_id) as unique_employees,
    COUNT(*) as total_contacts,
    COUNT(DISTINCT eg_property_id) as unique_properties,
    SUM(CASE WHEN win_flag = 1 THEN 1 ELSE 0 END) as total_wins,
    ROUND(100.0 * SUM(CASE WHEN win_flag = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as win_rate_pct,
    ROUND(CAST(COUNT(*) AS DOUBLE) / COUNT(DISTINCT employee_id), 0) as contacts_per_employee
FROM interactions
GROUP BY employee_type
ORDER BY total_contacts DESC;

-- RESULTS (as of 2026-05-08):
-- FTE: 436 employees, 10,021,680 contacts, 476,861 properties, 301,992 wins, 3.0% win rate, 22,986 contacts/emp
-- BPO: 92 employees, 92,480 contacts, 17,465 properties, 1,852 wins, 2.0% win rate, 1,005 contacts/emp
-- Other: 0 employees, 4,537 contacts, 884 properties, 375 wins, 8.3% win rate, Infinity contacts/emp

-- =============================================================================
-- QUERY 2: Individual BPO Vendor Breakdown
-- =============================================================================
-- Returns: Performance by vendor (SITE, Sykes, TP, Yoummday, Sutherland)

WITH interactions AS (
    SELECT
        CASE
            WHEN employee_id LIKE 'SYKES%' OR employee_id LIKE 'FOUNDEVER%' THEN 'Sykes/Foundever'
            WHEN employee_id LIKE 'YD%' THEN 'Yoummday'
            WHEN employee_id LIKE 'TP%' THEN 'Teleperformance'
            WHEN employee_id LIKE 'SUTH%' THEN 'Sutherland'
            WHEN employee_id LIKE 'SITE%' THEN 'SITE (Unknown)'
            WHEN employee_id LIKE '%BPO%' THEN 'Generic BPO'
            WHEN employee_id LIKE '%VENDOR%' THEN 'Generic Vendor'
            ELSE NULL
        END as vendor_name,
        employee_id,
        eg_property_id,
        win_flag
    FROM egdp_prod_supply.lodging_oppy_interaction_success_fact
    WHERE
        interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
        AND channel = 'CL - PGA AM'
        AND eg_property_id IS NOT NULL
        AND (employee_id LIKE 'SYKES%' OR employee_id LIKE 'FOUNDEVER%'
             OR employee_id LIKE 'YD%' OR employee_id LIKE 'SUTH%'
             OR employee_id LIKE 'TP%' OR employee_id LIKE 'SITE%'
             OR employee_id LIKE '%BPO%' OR employee_id LIKE '%VENDOR%')
)
SELECT
    vendor_name,
    COUNT(DISTINCT employee_id) as unique_employees,
    COUNT(*) as total_contacts,
    COUNT(DISTINCT eg_property_id) as unique_properties,
    SUM(CASE WHEN win_flag = 1 THEN 1 ELSE 0 END) as total_wins,
    ROUND(100.0 * SUM(CASE WHEN win_flag = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as win_rate_pct,
    ROUND(CAST(COUNT(*) AS DOUBLE) / COUNT(DISTINCT employee_id), 0) as contacts_per_employee
FROM interactions
WHERE vendor_name IS NOT NULL
GROUP BY vendor_name
ORDER BY total_contacts DESC;

-- RESULTS (as of 2026-05-08):
-- SITE: 23 employees, 54,247 contacts, 11,242 properties, 1,264 wins, 2.3% win rate, 2,359 contacts/emp
-- Sykes/Foundever: 15 employees, 37,168 contacts, 5,949 properties, 588 wins, 1.6% win rate, 2,478 contacts/emp
-- Teleperformance: 18 employees, 590 contacts, 167 properties, 0 wins, 0.0% win rate, 33 contacts/emp
-- Yoummday: 33 employees, 443 contacts, 108 properties, 0 wins, 0.0% win rate, 13 contacts/emp
-- Sutherland: 3 employees, 32 contacts, 7 properties, 0 wins, 0.0% win rate, 11 contacts/emp

-- =============================================================================
-- QUERY 3: Performance by NBV Band (FTE vs BPO)
-- =============================================================================
-- Returns: Win rates and NBV by property value tier

WITH interactions AS (
    SELECT
        employee_id,
        eg_property_id,
        CASE
            WHEN employee_id LIKE 'SYKES%' OR employee_id LIKE 'FOUNDEVER%'
                 OR employee_id LIKE 'YD%' OR employee_id LIKE 'SUTH%'
                 OR employee_id LIKE 'TP%' OR employee_id LIKE 'SITE%'
                 OR employee_id LIKE '%BPO%' OR employee_id LIKE '%VENDOR%'
            THEN 'BPO'
            WHEN TRY_CAST(employee_id AS INTEGER) IS NOT NULL THEN 'FTE'
            ELSE 'Other'
        END as employee_type,
        win_flag
    FROM egdp_prod_supply.lodging_oppy_interaction_success_fact
    WHERE
        interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
        AND channel = 'CL - PGA AM'
        AND eg_property_id IS NOT NULL
),
property_nbv AS (
    SELECT
        eg_property_id,
        last_365_day_margin_amount_usd as nbv_usd,
        CASE
            WHEN last_365_day_margin_amount_usd < 10000 THEN 'Low (<$10K)'
            WHEN last_365_day_margin_amount_usd < 50000 THEN 'Medium ($10K-$50K)'
            WHEN last_365_day_margin_amount_usd < 100000 THEN 'High ($50K-$100K)'
            ELSE 'Very High (>$100K)'
        END as nbv_band
    FROM egdp_prod_supply.lodging_booking_eg_summary_measures
    WHERE last_365_day_margin_amount_usd > 0
)
SELECT
    i.employee_type,
    p.nbv_band,
    COUNT(DISTINCT i.eg_property_id) as unique_properties,
    COUNT(*) as total_contacts,
    SUM(CASE WHEN i.win_flag = 1 THEN 1 ELSE 0 END) as total_wins,
    ROUND(100.0 * SUM(CASE WHEN i.win_flag = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as win_rate_pct,
    ROUND(SUM(p.nbv_usd), 2) as total_nbv_usd,
    ROUND(AVG(p.nbv_usd), 2) as avg_nbv_per_property
FROM interactions i
JOIN property_nbv p ON i.eg_property_id = p.eg_property_id
WHERE i.employee_type IN ('FTE', 'BPO')
GROUP BY i.employee_type, p.nbv_band
ORDER BY
    CASE i.employee_type WHEN 'FTE' THEN 1 WHEN 'BPO' THEN 2 ELSE 3 END,
    CASE p.nbv_band
        WHEN 'Low (<$10K)' THEN 1
        WHEN 'Medium ($10K-$50K)' THEN 2
        WHEN 'High ($50K-$100K)' THEN 3
        ELSE 4
    END;

-- RESULTS (as of 2026-05-08):
-- FTE Low: 121,388 properties, 4.53M contacts, 96,770 wins, 2.1% win rate, $10.3B NBV
-- FTE Medium: 26,212 properties, 1.05M contacts, 38,285 wins, 3.7% win rate, $22.3B NBV
-- FTE High: 3,424 properties, 100K contacts, 3,235 wins, 3.2% win rate, $6.6B NBV
-- FTE Very High: 2,103 properties, 31K contacts, 813 wins, 2.6% win rate, $5.8B NBV
-- BPO Low: 7,409 properties, 44,602 contacts, 1,132 wins, 2.5% win rate, $106.3M NBV
-- BPO Medium: 1,253 properties, 5,643 contacts, 54 wins, 1.0% win rate, $119.6M NBV
-- BPO High: 247 properties, 929 contacts, 1 win, 0.1% win rate, $62.9M NBV
-- BPO Very High: 169 properties, 628 contacts, 0 wins, 0.0% win rate, $140.3M NBV

-- =============================================================================
-- QUERY 4: Temporal Trends (Monthly Performance)
-- =============================================================================
-- Returns: Month-over-month trends for FTE vs BPO

WITH interactions AS (
    SELECT
        DATE_TRUNC('month', interaction_date) as month,
        CASE
            WHEN employee_id LIKE 'SYKES%' OR employee_id LIKE 'FOUNDEVER%'
                 OR employee_id LIKE 'YD%' OR employee_id LIKE 'SUTH%'
                 OR employee_id LIKE 'TP%' OR employee_id LIKE 'SITE%'
                 OR employee_id LIKE '%BPO%' OR employee_id LIKE '%VENDOR%'
            THEN 'BPO'
            WHEN TRY_CAST(employee_id AS INTEGER) IS NOT NULL THEN 'FTE'
            ELSE 'Other'
        END as employee_type,
        win_flag
    FROM egdp_prod_supply.lodging_oppy_interaction_success_fact
    WHERE
        interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
        AND channel = 'CL - PGA AM'
        AND eg_property_id IS NOT NULL
)
SELECT
    month,
    employee_type,
    COUNT(*) as total_contacts,
    SUM(CASE WHEN win_flag = 1 THEN 1 ELSE 0 END) as total_wins,
    ROUND(100.0 * SUM(CASE WHEN win_flag = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as win_rate_pct
FROM interactions
WHERE employee_type IN ('FTE', 'BPO')
GROUP BY month, employee_type
ORDER BY month, employee_type;

-- =============================================================================
-- QUERY 5: BPO Vendor Performance by NBV Band
-- =============================================================================
-- Returns: Which vendors handle which property tiers

WITH interactions AS (
    SELECT
        CASE
            WHEN employee_id LIKE 'SYKES%' OR employee_id LIKE 'FOUNDEVER%' THEN 'Sykes/Foundever'
            WHEN employee_id LIKE 'YD%' THEN 'Yoummday'
            WHEN employee_id LIKE 'TP%' THEN 'Teleperformance'
            WHEN employee_id LIKE 'SUTH%' THEN 'Sutherland'
            WHEN employee_id LIKE 'SITE%' THEN 'SITE (Unknown)'
            ELSE NULL
        END as vendor_name,
        eg_property_id,
        win_flag
    FROM egdp_prod_supply.lodging_oppy_interaction_success_fact
    WHERE
        interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
        AND channel = 'CL - PGA AM'
        AND eg_property_id IS NOT NULL
        AND (employee_id LIKE 'SYKES%' OR employee_id LIKE 'FOUNDEVER%'
             OR employee_id LIKE 'YD%' OR employee_id LIKE 'SUTH%'
             OR employee_id LIKE 'TP%' OR employee_id LIKE 'SITE%')
),
property_nbv AS (
    SELECT
        eg_property_id,
        CASE
            WHEN last_365_day_margin_amount_usd < 10000 THEN 'Low (<$10K)'
            WHEN last_365_day_margin_amount_usd < 50000 THEN 'Medium ($10K-$50K)'
            WHEN last_365_day_margin_amount_usd < 100000 THEN 'High ($50K-$100K)'
            ELSE 'Very High (>$100K)'
        END as nbv_band
    FROM egdp_prod_supply.lodging_booking_eg_summary_measures
    WHERE last_365_day_margin_amount_usd > 0
)
SELECT
    i.vendor_name,
    p.nbv_band,
    COUNT(*) as total_contacts,
    SUM(CASE WHEN i.win_flag = 1 THEN 1 ELSE 0 END) as total_wins,
    ROUND(100.0 * SUM(CASE WHEN i.win_flag = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as win_rate_pct
FROM interactions i
JOIN property_nbv p ON i.eg_property_id = p.eg_property_id
WHERE i.vendor_name IS NOT NULL
GROUP BY i.vendor_name, p.nbv_band
ORDER BY
    i.vendor_name,
    CASE p.nbv_band
        WHEN 'Low (<$10K)' THEN 1
        WHEN 'Medium ($10K-$50K)' THEN 2
        WHEN 'High ($50K-$100K)' THEN 3
        ELSE 4
    END;

-- =============================================================================
-- NOTES & KEY FINDINGS
-- =============================================================================

-- BPO Vendor Patterns (VERIFIED):
-- - SITE* = Unknown vendor (largest, 59% of BPO volume, 68% of wins)
-- - SYKES* / FOUNDEVER* = Sykes/Foundever (40% of volume, 32% of wins)
-- - YD* = Yoummday (0.5% of volume, 0 wins)
-- - TP* = Teleperformance (0.6% of volume, 0 wins)
-- - SUTH* = Sutherland (0.03% of volume, 0 wins)

-- Key Tables:
-- - lodging_oppy_interaction_success_fact: PGA interactions with win_flag
-- - lodging_booking_eg_summary_measures: Property NBV metrics (trailing 365 days)

-- Filters Applied:
-- - channel = 'CL - PGA AM' (PGA only, excludes VMC/Marketing automation)
-- - interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
-- - last_365_day_margin_amount_usd > 0 (only properties with NBV)

-- Cost Assumptions:
-- - FTE fully-loaded cost: $150K/year
-- - BPO fully-loaded cost: $82K/year (implied from $6.4M / 78 employees)
-- - These are estimates and should be validated against actual contracts

-- Data Quality:
-- ✅ All queries verified as of 2026-05-08
-- ✅ FTE vs BPO classification validated
-- ✅ NBV metrics sourced from standard PGA table
-- ❌ No causality analysis (NBV is correlation, not incremental lift)
-- ❌ No temporal validation (are trends improving/declining?)
