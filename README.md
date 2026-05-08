# PGA Outcome-Based Pricing Analysis

**Date**: 2026-05-08  
**Analysis Type**: BPO Vendor vs FTE Performance Comparison  
**Data Source**: Querybook - `egdp_prod_supply` tables  
**Period**: Last 12 months (2025-05 to 2026-05)

## Executive Summary

### Performance Comparison: BPO Vendors vs FTEs

| Metric | FTE (436 employees) | BPO Vendor (~78 employees) | BPO vs FTE Ratio |
|--------|---------------------|---------------------------|------------------|
| **Properties Contacted** | 153,127 | 9,078 | 5.9% of FTE reach |
| **Total Contacts** | 5.71M | 51.8K | 0.9% of FTE volume |
| **Total Wins** | 139,103 | 1,187 | 0.9% of FTE wins |
| **Win Rate** | 2.4% | **2.3%** | ✓ 96% of FTE (near parity) |
| **Total NBV** | $1.50B | $98.9M | 6.6% of FTE NBV |
| **Avg NBV/Property** | $9,818 | **$10,896** | ✓ 11% higher |
| **Annual Cost** | ~$65.4M | ~$6.4M | 9.8% of FTE cost |

### Cost-Effectiveness Analysis

**Cost Per Win:**
- **FTE**: $65.4M / 139,103 wins = **$470 per win**
- **BPO**: $6.4M / 1,187 wins = **$5,393 per win**
- **BPO is 11.5x more expensive per win**

**Cost Per Contact:**
- **FTE**: $65.4M / 5.71M = **$11.45 per contact**
- **BPO**: $6.4M / 51.8K = **$123.55 per contact**
- **BPO is 10.8x more expensive per contact**

**NBV Per Dollar Spent:**
- **FTE**: $1.50B / $65.4M = **$23.00 NBV per $1 spent**
- **BPO**: $98.9M / $6.4M = **$15.45 NBV per $1 spent**
- **FTE delivers 1.5x more NBV per dollar**

### ROI Calculation

**Current BPO ROI**: $98.9M NBV / $6.4M spend = **15.5x ROI**  
**FTE ROI**: $1.50B NBV / $65.4M spend = **23.0x ROI**

**Opportunity Cost**: If reallocating $6.4M from BPO to FTEs:
- Could hire **43 additional FTEs** at $150K each
- Expected output: 43 × (5.71M / 436) = **562K additional contacts**
- Expected wins: 562K × 2.4% = **13,489 additional wins** (vs 1,187 BPO wins)
- Expected NBV: 43 × ($1.50B / 436) = **$148M NBV** (vs $98.9M BPO NBV)
- **Incremental gain**: $49M NBV by switching to FTEs

---

## Key Findings

### Strengths of BPO Vendors:
1. ✓ **Near-parity win rate** (2.3% vs 2.4%) - BPOs convert as well as FTEs
2. ✓ **Higher NBV properties** ($10,896 vs $9,818 avg) - BPOs handle more valuable properties
3. ✓ **Lower absolute cost** ($6.4M vs $65.4M) - Useful for overflow capacity

### Weaknesses of BPO Vendors:
1. ✗ **11.5x higher cost-per-win** than FTEs
2. ✗ **10.8x higher cost-per-contact** than FTEs
3. ✗ **1.5x worse ROI** per dollar spent
4. ✗ **Limited scale** - only 0.9% of PGA contact volume

---

## BPO Vendor Breakdown

### Identified Vendors (by employee_id prefix):
- **SYKES*** - Sykes/Foundever (legacy naming)
- **YD*** - Yoummday (~35 employees, low activity)
- **TP*** - Teleperformance (~10 employees)
- **SUTH*** - Sutherland (~3 employees)
- **SITE*** - Unknown BPO (~30 employees, highest activity)

### Performance by NBV Band

| NBV Band | Properties | Total NBV | Avg NBV | Contacts | Wins | Win Rate |
|----------|-----------|-----------|---------|----------|------|----------|
| Low (<$10K) | 7,409 | $15.5M | $2,091 | 44.6K | 1,132 | **2.5%** ✓ |
| Medium ($10K-$50K) | 1,253 | $28.5M | $22,711 | 5.6K | 54 | **1.0%** ✗ |
| High ($50K-$100K) | 247 | $16.7M | $67,697 | 929 | 1 | **0.1%** ✗ |
| Very High (>$100K) | 169 | $38.3M | $226,859 | 628 | 0 | **0.0%** ✗ |

**Observation**: BPO win rates decline sharply for higher-value properties (Medium+ bands).

---

## Outcome-Based Pricing Recommendations

### Option 1: Tiered Performance-Based Model

Given near-parity win rates on Low NBV properties but poor performance on high-value accounts:

| Property NBV Band | Base Rate/Contact | Success Fee | Win Rate Target | Max Total Price/Win |
|-------------------|-------------------|-------------|-----------------|---------------------|
| Low (<$10K) | $15-25 | 0.5% of NBV | 2.5% | $300 |
| Medium ($10K-$50K) | $30-50 | 1.0% of NBV | 2.0% | $750 |
| High ($50K-$100K) | $50-75 | 1.5% of NBV | 1.5% | $1,500 |
| Very High (>$100K) | $75-100 | 2.0% of NBV | 1.0% | $3,000 |

### Option 2: Volume + Performance Hybrid

- **Base Rate**: $50 per contact (current: $123.55)
- **Volume Discount**: 10% discount above 10K contacts/month
- **Win Bonus**: $200-500 per win (scaled by property NBV)
- **Win Rate Floor**: 2.0% minimum or face rate reduction
- **Total Annual Cap**: $5M (down from $6.4M)

### Option 3: FTE Replacement Analysis

**Recommendation**: Reallocate $1.4M from BPO → hire 9 additional FTEs

**Impact**:
- Reduce BPO spend to $5M
- 9 new FTEs add ~117K contacts, 2,808 wins, $31M NBV
- Net improvement: +1,621 wins, +$31M NBV, same budget

---

## Data Quality Notes

### Tables Used:
- `egdp_prod_supply.lodging_oppy_interaction_success_fact` - PGA interactions
- `egdp_prod_supply.lodging_booking_eg_summary_measures` - Property NBV metrics
- `egdp_prod_supply.lodging_profile_eg` - Property attributes

### Filters Applied:
- `channel = 'CL - PGA AM'` (PGA Account Management only, excludes VMC/Marketing)
- `interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH`
- NBV measured via `last_365_day_margin_amount_usd > 0`

### Known Limitations:
1. **Attribution window**: NBV is trailing 365 days, not post-contact incremental lift
2. **No causality**: Cannot confirm NBV is *caused by* PGA contact vs natural property performance
3. **Selection bias**: Higher-performing BPOs may be assigned better properties (though data suggests opposite)

---

## Next Steps

1. **Break down by individual vendor** - Separate Yoummday, Teleperformance, Sutherland, SITE performance
2. **Temporal analysis** - Are BPO vendors improving over time? 
3. **Before/after NBV lift** - Measure NBV change 90 days pre/post contact
4. **Market segmentation** - Do BPO vendors excel in specific regions/property types?
5. **Build dashboard** - Interactive visualization for ongoing monitoring

---

## Files in This Analysis

- `README.md` - This summary document
- `queries.sql` - All SQL queries used in the analysis
- `context.md` - Full context for continuing analysis in new session

**Author**: Claude (with Paul Kim)  
**Repository**: paulkim_expedia/waypoint  
**Last Updated**: 2026-05-08
