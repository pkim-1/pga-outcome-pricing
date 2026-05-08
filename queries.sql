-- PGA Outcome-Based Pricing Analysis - SQL Queries
-- Date: 2026-05-08
-- Database: Querybook - egdp_prod_supply schema
-- Engine: Trino (shared-adhoc-trino, engine_id: 2)

-- =============================================================================
-- QUERY 1: BPO Vendor vs FTE Performance Comparison (CORRECTED)
-- =============================================================================
-- This is the main query used for the analysis
-- Includes corrected BPO vendor identification: SYKES, YD, SUTH, TP, SITE

WITH pga_interactions_by_type AS (
    -- Classify interactions by employee type with corrected BPO identification
    SELECT DISTINCT
        eg_property_id,
        CASE
            WHEN employee_id LIKE 'SYKES%' OR employee_id LIKE 'FOUNDEVER%'
                 OR employee_id LIKE 'YD%' OR employee_id LIKE 'SUTH%'
                 OR employee_id LIKE 'TP%' OR employee_id LIKE 'SITE%'
                 OR employee_id LIKE '%BPO%' OR employee_id LIKE '%VENDOR%'
            THEN 'BPO Vendor'
            WHEN TRY_CAST(employee_id AS INTEGER) IS NOT NULL THEN 'FTE'
            ELSE 'Other'
        END as employee_type,
        COUNT(*) as contact_count,
        SUM(CASE WHEN win_flag = 1 THEN 1 ELSE 0 END) as win_count
    FROM egdp_prod_supply.lodging_oppy_interaction_success_fact
    WHERE
        interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
        AND channel = 'CL - PGA AM'
        AND eg_property_id IS NOT NULL
    GROUP BY
        eg_property_id,
        CASE
            WHEN employee_id LIKE 'SYKES%' OR employee_id LIKE 'FOUNDEVER%'
                 OR employee_id LIKE 'YD%' OR employee_id LIKE 'SUTH%'
                 OR employee_id LIKE 'TP%' OR employee_id LIKE 'SITE%'
                 OR employee_id LIKE '%BPO%' OR employee_id LIKE '%VENDOR%'
            THEN 'BPO Vendor'
            WHEN TRY_CAST(employee_id AS INTEGER) IS NOT NULL THEN 'FTE'
            ELSE 'Other'
        END
),
property_metrics AS (
    -- Revenue/NBV metrics by property
    SELECT
        eg_property_id,
        last_365_day_margin_amount_usd as nbv_usd,
        last_365_day_net_order_count as booking_count,
        CASE
            WHEN last_365_day_margin_amount_usd < 10000 THEN 'Low (<$10K)'
            WHEN last_365_day_margin_amount_usd < 50000 THEN 'Medium ($10K-$50K)'
            WHEN last_365_day_margin_amount_usd < 100000 THEN 'High ($50K-$100K)'
            ELSE 'Very High (>$100K)'
        END as nbv_band
    FROM egdp_prod_supply.lodging_booking_eg_summary_measures
    WHERE
        last_365_day_margin_amount_usd > 0
)
-- Final aggregation by employee type and NBV band
SELECT
    COALESCE(pi.employee_type, 'Not Contacted') as contact_type,
    pm.nbv_band,
    COUNT(DISTINCT pm.eg_property_id) as property_count,
    ROUND(SUM(pm.nbv_usd), 2) as total_nbv_usd,
    ROUND(AVG(pm.nbv_usd), 2) as avg_nbv_per_property,
    SUM(pm.booking_count) as total_bookings,
    ROUND(AVG(pm.booking_count), 2) as avg_bookings_per_property,
    SUM(COALESCE(pi.contact_count, 0)) as total_contacts,
    SUM(COALESCE(pi.win_count, 0)) as total_wins,
    CASE
        WHEN SUM(COALESCE(pi.contact_count, 0)) > 0
        THEN ROUND(100.0 * SUM(COALESCE(pi.win_count, 0)) / SUM(COALESCE(pi.contact_count, 0)), 2)
        ELSE 0
    END as win_rate_percent
FROM property_metrics pm
LEFT JOIN pga_interactions_by_type pi
    ON pm.eg_property_id = pi.eg_property_id
GROUP BY
    COALESCE(pi.employee_type, 'Not Contacted'),
    pm.nbv_band
ORDER BY
    CASE contact_type
        WHEN 'FTE' THEN 1
        WHEN 'BPO Vendor' THEN 2
        WHEN 'Other' THEN 3
        ELSE 4
    END,
    nbv_band;

-- =============================================================================
-- QUERY 2: Employee Type Breakdown (Summary Stats)
-- =============================================================================
SELECT
    CASE
        WHEN employee_id LIKE 'SYKES%' OR employee_id LIKE 'FOUNDEVER%'
             OR employee_id LIKE 'YD%' OR employee_id LIKE 'SUTH%'
             OR employee_id LIKE 'TP%' OR employee_id LIKE 'SITE%'
             OR employee_id LIKE '%BPO%' OR employee_id LIKE '%VENDOR%'
        THEN 'BPO Vendor'
        WHEN TRY_CAST(employee_id AS INTEGER) IS NOT NULL THEN 'FTE (Numeric ID)'
        ELSE 'Other/Unknown'
    END as employee_type,
    COUNT(DISTINCT employee_id) as unique_employees,
    COUNT(*) as total_interactions,
    SUM(CASE WHEN win_flag = 1 THEN 1 ELSE 0 END) as total_wins,
    COUNT(DISTINCT eg_property_id) as unique_properties_contacted
FROM egdp_prod_supply.lodging_oppy_interaction_success_fact
WHERE
    interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
    AND channel = 'CL - PGA AM'
    AND eg_property_id IS NOT NULL
GROUP BY
    CASE
        WHEN employee_id LIKE 'SYKES%' OR employee_id LIKE 'FOUNDEVER%'
             OR employee_id LIKE 'YD%' OR employee_id LIKE 'SUTH%'
             OR employee_id LIKE 'TP%' OR employee_id LIKE 'SITE%'
             OR employee_id LIKE '%BPO%' OR employee_id LIKE '%VENDOR%'
        THEN 'BPO Vendor'
        WHEN TRY_CAST(employee_id AS INTEGER) IS NOT NULL THEN 'FTE (Numeric ID)'
        ELSE 'Other/Unknown'
    END
ORDER BY total_interactions DESC;

-- =============================================================================
-- QUERY 3: Investigate "Other" Employee Bucket
-- =============================================================================
SELECT
    employee_id,
    COUNT(*) as total_interactions,
    COUNT(DISTINCT eg_property_id) as unique_properties,
    SUM(CASE WHEN win_flag = 1 THEN 1 ELSE 0 END) as total_wins,
    MIN(interaction_date) as first_interaction,
    MAX(interaction_date) as last_interaction
FROM egdp_prod_supply.lodging_oppy_interaction_success_fact
WHERE
    interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
    AND channel = 'CL - PGA AM'
    AND eg_property_id IS NOT NULL
    AND NOT (employee_id LIKE 'SYKES%' OR employee_id LIKE 'FOUNDEVER%'
             OR employee_id LIKE 'YD%' OR employee_id LIKE 'SUTH%'
             OR employee_id LIKE 'TP%' OR employee_id LIKE 'SITE%'
             OR employee_id LIKE '%BPO%' OR employee_id LIKE '%VENDOR%')
    AND TRY_CAST(employee_id AS INTEGER) IS NULL
GROUP BY employee_id
ORDER BY total_interactions DESC
LIMIT 100;

-- =============================================================================
-- QUERY 4: Channel Breakdown (All CL channels)
-- =============================================================================
SELECT
    channel,
    COUNT(DISTINCT employee_id) as unique_employees,
    COUNT(*) as total_interactions,
    COUNT(DISTINCT eg_property_id) as unique_properties
FROM egdp_prod_supply.lodging_oppy_interaction_success_fact
WHERE
    interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
    AND channel LIKE 'CL%'
    AND eg_property_id IS NOT NULL
GROUP BY channel
ORDER BY total_interactions DESC;

-- =============================================================================
-- QUERY 5: Overall PGA Impact (All Contacted vs Not Contacted)
-- =============================================================================
WITH pga_interactions AS (
    SELECT DISTINCT
        eg_property_id,
        COUNT(*) as contact_count,
        SUM(CASE WHEN win_flag = 1 THEN 1 ELSE 0 END) as win_count
    FROM egdp_prod_supply.lodging_oppy_interaction_success_fact
    WHERE
        interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
        AND channel = 'CL - PGA AM'
        AND eg_property_id IS NOT NULL
    GROUP BY eg_property_id
),
property_metrics AS (
    SELECT
        eg_property_id,
        last_365_day_margin_amount_usd as nbv_usd,
        last_365_day_net_order_count as booking_count,
        CASE
            WHEN last_365_day_margin_amount_usd < 10000 THEN 'Low (<$10K)'
            WHEN last_365_day_margin_amount_usd < 50000 THEN 'Medium ($10K-$50K)'
            WHEN last_365_day_margin_amount_usd < 100000 THEN 'High ($50K-$100K)'
            ELSE 'Very High (>$100K)'
        END as nbv_band
    FROM egdp_prod_supply.lodging_booking_eg_summary_measures
    WHERE
        last_365_day_margin_amount_usd > 0
)
SELECT
    CASE WHEN pi.eg_property_id IS NOT NULL THEN 'PGA Contacted' ELSE 'Not Contacted' END as cohort,
    pm.nbv_band,
    COUNT(DISTINCT pm.eg_property_id) as property_count,
    ROUND(SUM(pm.nbv_usd), 2) as total_nbv_usd,
    ROUND(AVG(pm.nbv_usd), 2) as avg_nbv_per_property,
    SUM(pm.booking_count) as total_bookings,
    ROUND(AVG(pm.booking_count), 2) as avg_bookings_per_property,
    SUM(COALESCE(pi.contact_count, 0)) as total_pga_contacts,
    SUM(COALESCE(pi.win_count, 0)) as total_pga_wins
FROM property_metrics pm
LEFT JOIN pga_interactions pi
    ON pm.eg_property_id = pi.eg_property_id
GROUP BY
    CASE WHEN pi.eg_property_id IS NOT NULL THEN 'PGA Contacted' ELSE 'Not Contacted' END,
    pm.nbv_band
ORDER BY
    cohort DESC,
    nbv_band;

-- =============================================================================
-- QUERY 6: Sample PGA Interactions (Explore Data Structure)
-- =============================================================================
SELECT
    employee_id,
    sf_employee_id,
    sf_creator_role,
    contact_method,
    COUNT(*) as interaction_count
FROM egdp_prod_supply.lodging_oppy_interaction_success_fact
WHERE
    interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
    AND channel = 'CL - PGA AM'
    AND eg_property_id IS NOT NULL
GROUP BY employee_id, sf_employee_id, sf_creator_role, contact_method
ORDER BY interaction_count DESC
LIMIT 50;

-- =============================================================================
-- QUERY 7: Table Schema Checks
-- =============================================================================
-- Check lodging_oppy_interaction_success_fact schema
DESCRIBE egdp_prod_supply.lodging_oppy_interaction_success_fact;

-- Check lodging_booking_eg_summary_measures schema
DESCRIBE egdp_prod_supply.lodging_booking_eg_summary_measures;

-- Check lodging_profile_eg schema sample
SELECT * FROM egdp_prod_supply.lodging_profile_eg LIMIT 1;

-- =============================================================================
-- NOTES
-- =============================================================================
-- BPO Vendor Patterns Identified:
-- - SYKES* = Sykes (now Foundever)
-- - YD* = Yoummday (~35 employees, low activity)
-- - TP* = Teleperformance (~10 employees)
-- - SUTH* = Sutherland (~3 employees)
-- - SITE* = Unknown BPO vendor (~30 employees, high activity)
--
-- Key Tables:
-- - lodging_oppy_interaction_success_fact: PGA interactions with win_flag
-- - lodging_booking_eg_summary_measures: Property NBV metrics (trailing 365 days)
-- - lodging_profile_eg: Property attributes (tier, region, etc.)
--
-- Filters:
-- - channel = 'CL - PGA AM' (PGA only, excludes VMC/Marketing automation)
-- - interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
-- - last_365_day_margin_amount_usd > 0 (only properties with NBV)
