# Context for Continuing PGA Outcome-Based Pricing Analysis

**Session Date**: 2026-05-08  
**Analysis Status**: BPO vs FTE comparison complete, ready for next phase

---

## Quick Resume Prompt

Paste this in a new conversation to continue:

```
I was analyzing outcome-based pricing for PGA BPO vendors vs FTEs using Querybook.

**Key findings saved to**: `/Users/paulkim/analysis/pga-outcome-pricing/`
- README.md - full analysis summary
- queries.sql - all SQL queries
- context.md - this file

**Latest Results (CORRECTED with all BPO vendors):**

| Metric | FTE (436) | BPO (~78) | Ratio |
|--------|-----------|-----------|-------|
| Contacts | 5.71M | 51.8K | 0.9% |
| Win Rate | 2.4% | **2.3%** | 96% ✓ |
| Avg NBV/Property | $9,818 | **$10,896** | 11% higher ✓ |
| Cost/Win | $470 | **$5,393** | 11.5x worse ✗ |
| NBV per $1 | $23 | **$15.45** | 1.5x worse ✗ |

**BPO vendors identified**: SYKES, YD (Yoummday), TP (Teleperformance), SUTH (Sutherland), SITE (unknown)

**Next steps**:
1. Break down by individual vendor (Yoummday vs Teleperformance vs SITE performance)
2. Build interactive dashboard
3. Analyze temporal trends (are BPOs improving?)
4. Calculate incremental NBV lift (before/after contact)

**Continue from here.**
```

---

## Environment Setup

### Querybook Access
- **Engine**: `shared-adhoc-trino (egap-ue1)`, engine_id: 2
- **Schema**: `egdp_prod_supply`
- **Authentication**: MCP server configured (mcp__querybook__*)

### Key Tables
```sql
egdp_prod_supply.lodging_oppy_interaction_success_fact  -- PGA interactions
egdp_prod_supply.lodging_booking_eg_summary_measures    -- Property NBV metrics
egdp_prod_supply.lodging_profile_eg                     -- Property attributes
```

### Data Filters Applied
```sql
WHERE interaction_date >= CURRENT_DATE - INTERVAL '12' MONTH
  AND channel = 'CL - PGA AM'  -- PGA only, excludes VMC/Marketing
  AND eg_property_id IS NOT NULL
```

---

## Analysis History & Key Decisions

### 1. Initial Analysis (INCORRECT)
- **Issue**: Only identified 15 BPO employees (SYKES pattern only)
- **Result**: Understated BPO performance (1.6% win rate, $53.2M NBV)

### 2. "Other" Bucket Investigation
- **Found**: 77 additional BPO employees with patterns:
  - YD* = Yoummday
  - TP* = Teleperformance  
  - SUTH* = Sutherland
  - SITE* = Unknown BPO vendor

### 3. Corrected Analysis
- **Total BPO**: ~78 employees, 51.8K contacts, 1,187 wins
- **Win rate**: 2.3% (near FTE parity!)
- **Total NBV**: $98.9M (nearly 2x initial estimate)

### 4. Cost Analysis Assumptions
- **FTE fully-loaded cost**: $150K/year × 436 = $65.4M
- **BPO annual spend**: $6.4M (from user context)
- **BPO breakdown** (estimated):
  - Foundever: ~$3M
  - Yoummday: ~$1.3M
  - Sutherland: ~$0.08M
  - Teleperformance + SITE: ~$2M (assumed)

---

## Data Quality & Limitations

### Known Issues
1. **No causality**: NBV measured as trailing 365-day margin, not incremental lift from PGA contact
2. **Attribution window**: Cannot distinguish NBV *caused by* PGA vs natural property performance
3. **Selection bias**: No control for property assignment (BPO may get harder/easier accounts)
4. **Missing vendor mapping**: "SITE" prefix not identified - likely a major BPO but unknown

### What's Validated
- ✓ All analysis is PGA-specific (channel = 'CL - PGA AM')
- ✓ BPO vendor patterns confirmed via employee_id inspection
- ✓ Win rates and contact volumes cross-validated
- ✓ NBV sourced from booking_eg_summary_measures (standard PGA metric)

---

## Next Analysis Options

### Option A: Individual Vendor Breakdown
**Goal**: Compare Yoummday vs Teleperformance vs SITE vs Sutherland

**Query**:
```sql
-- Add vendor-specific classification in CASE statement
CASE
    WHEN employee_id LIKE 'YD%' THEN 'Yoummday'
    WHEN employee_id LIKE 'TP%' THEN 'Teleperformance'
    WHEN employee_id LIKE 'SUTH%' THEN 'Sutherland'
    WHEN employee_id LIKE 'SITE%' THEN 'SITE (Unknown)'
    WHEN employee_id LIKE 'SYKES%' THEN 'Sykes/Foundever'
    ...
END as vendor_name
```

**Expected Insights**:
- Which vendor has best win rate?
- Which vendor handles highest NBV properties?
- Cost-per-win by vendor (need spend breakdown)

### Option B: Temporal Trends Analysis
**Goal**: Are BPO vendors improving over time?

**Query**:
```sql
-- Add date bucketing
DATE_TRUNC('month', interaction_date) as month,
...
GROUP BY month, employee_type
ORDER BY month
```

**Expected Insights**:
- Month-over-month win rate trends
- Ramp time for new BPO vendors
- Seasonal patterns

### Option C: Incremental NBV Lift (Before/After)
**Goal**: Measure NBV change 90 days pre/post PGA contact

**Approach**:
1. Join `lodging_booking_eg_book_daily_fact` for daily NBV
2. Compare NBV 90 days before first contact vs 90 days after
3. Control group: properties not contacted

**Expected Insights**:
- True incremental lift attributable to PGA
- ROI calculation based on causation, not correlation

### Option D: Interactive Dashboard
**Goal**: Visualize BPO vs FTE performance for ongoing monitoring

**Tech Stack**:
- Python (Plotly/Dash) or HTML/JavaScript
- Connect to Querybook API or export data
- Charts: Win rate trends, NBV by vendor, cost efficiency

**Expected Deliverable**:
- Self-service dashboard for PGA leadership
- Filter by vendor, date range, NBV band
- Export to PDF for exec review

---

## Outcome-Based Pricing Frameworks (Summary)

### Framework 1: Tiered by NBV Band
- Low properties: $15-25/contact + 0.5% NBV success fee
- High properties: $75-100/contact + 2% NBV success fee
- Win rate floors: 2.5% (Low), 1.5% (High)

### Framework 2: Volume + Performance Hybrid
- Base: $50/contact (vs current $123.55)
- Volume discount: 10% above 10K contacts/month
- Win bonus: $200-500 per win (scaled by NBV)
- Annual cap: $5M (down from $6.4M)

### Framework 3: FTE Replacement
- Reallocate $1.4M from BPO → hire 9 FTEs
- Expected: +117K contacts, +2,808 wins, +$31M NBV
- Keep BPO at reduced $5M for overflow capacity

---

## Open Questions

1. **Who is "SITE"?** - 30 employees, 54K interactions, but unknown vendor
2. **Why do BPO win rates drop for high-value properties?** - Training? Complexity? Property assignment?
3. **What's the true incremental lift?** - Need before/after NBV analysis
4. **Can we get BPO vendor contracts?** - To validate $6.4M spend allocation
5. **Are there regional differences?** - Do BPOs excel in EMEA vs NORAM?

---

## File Locations

All analysis files stored in:
```
/Users/paulkim/analysis/pga-outcome-pricing/
├── README.md       # Executive summary and recommendations
├── queries.sql     # All SQL queries used
├── context.md      # This file
└── (future)
    ├── vendor-breakdown.md
    ├── temporal-analysis.md
    └── dashboard/
```

Git repo: `paulkim_expedia/waypoint`

---

## Contact & Collaboration

**Stakeholders**:
- John Sheahan (PGA Analytics) - data owner, BPO vendor tracking
- Jann (mentioned in 1:1 transcripts) - pricing discussion context
- Erica (Stelzer or Trevino?) - check meeting transcripts for context

**Next Meeting Topics**:
1. Share BPO vs FTE findings
2. Discuss pricing model options
3. Get vendor contract details (spend allocation)
4. Align on incremental lift measurement approach

---

**Last Updated**: 2026-05-08  
**Session Context Saved**: Ready to continue in new conversation
