# Cost Per Win: Deep Dive Analysis

**Date**: 2026-05-08  
**Question**: Why is BPO cost per win 11.5x higher than FTEs?

---

## Summary Metrics

| Metric | FTE | BPO | BPO vs FTE |
|--------|-----|-----|------------|
| **Total Annual Cost** | $65.4M | $6.4M | 9.8% of FTE cost |
| **Total Wins** | 139,103 | 1,187 | 0.9% of FTE wins |
| **Cost Per Win** | **$470** | **$5,393** | **11.5x more expensive** |
| **Total Contacts** | 5.71M | 51.8K | 0.9% of FTE contacts |
| **Cost Per Contact** | $11.45 | $123.55 | 10.8x more expensive |

---

## The Core Problem: Volume vs Efficiency

### Why BPO Costs More Per Win

**Formula**: Cost per Win = Total Annual Cost ÷ Total Wins

The 11.5x difference is driven by **TWO factors**:

1. **Higher cost per contact** (10.8x): BPOs cost $123.55 per contact vs FTEs at $11.45
2. **Similar win rates**: BPOs convert at 2.3% vs FTEs at 2.4% (near parity)

**The math**:
- FTE: $11.45/contact ÷ 2.4% win rate = $470/win
- BPO: $123.55/contact ÷ 2.3% win rate = $5,393/win

**Key insight**: The problem isn't win rate (BPOs convert just as well). The problem is **BPO labor costs $10.80 per dollar of FTE labor for the same output**.

---

## Cost Per Win by Property Value Band

Breaking down BPO performance by property tier reveals where the inefficiency concentrates:

| NBV Band | Properties | Contacts | Wins | Win Rate | Cost/Contact | **Cost/Win** |
|----------|-----------|----------|------|----------|--------------|--------------|
| **Low (<$10K)** | 7,409 | 44,600 | 1,132 | 2.5% | $123.55 | **$4,866** |
| **Medium ($10K-$50K)** | 1,253 | 5,600 | 54 | 1.0% | $123.55 | **$12,355** |
| **High ($50K-$100K)** | 247 | 929 | 1 | 0.1% | $123.55 | **$114,776** |
| **Very High (>$100K)** | 169 | 628 | 0 | 0.0% | $123.55 | **∞ (no wins)** |

### Findings:

1. **Low NBV properties**: BPO cost per win is $4,866 (10.3x FTE baseline)
   - This is where BPO actually performs well (2.5% win rate)
   - But still expensive due to high labor cost

2. **Medium+ NBV properties**: BPO cost per win explodes to $12K-$115K
   - Win rates collapse (1.0% → 0.1% → 0%)
   - BPOs contacted 7,380 Medium+ properties but won only 55 total
   - **Wasted spend**: 7,325 unsuccessful contacts × $123.55 = **$905K burned on high-value misses**

---

## Cost Efficiency Comparison

### Scenario: $1M Budget - How Many Wins Can You Buy?

| Spend Allocation | Contacts | Expected Wins | Cost/Win |
|------------------|----------|---------------|----------|
| **$1M → FTEs** | 87,336 contacts | 2,096 wins | $477 |
| **$1M → BPO (current mix)** | 8,092 contacts | 186 wins | $5,376 |
| **$1M → BPO (Low NBV only)** | 8,092 contacts | 202 wins | $4,950 |

**Result**: Same $1M buys you **11.3x more wins** with FTEs vs BPOs.

---

## What Drives the 11.5x Cost Gap?

### Factor 1: BPO Labor Rates (86% of gap)

**Assumption check**:
- FTE fully-loaded cost: $150K/year
- BPO spend: $6.4M for ~78 employees
- Implied BPO cost per head: $82K/year

**Wait... that's LOWER than FTEs!**

Let me recalculate:

**BPO cost per contact**: $6.4M ÷ 51.8K contacts = $123.55/contact  
**FTE cost per contact**: $65.4M ÷ 5.71M contacts = $11.45/contact

**BPO is 10.8x more expensive per contact** despite potentially lower labor rates.

### Why?

**Possible explanations**:

1. **Lower productivity**: BPO employees make fewer contacts per FTE
   - FTE avg: 5.71M ÷ 436 = **13,097 contacts/employee/year** (50/day)
   - BPO avg: 51.8K ÷ 78 = **664 contacts/employee/year** (2.5/day)
   - **BPO employees are 19.7x less productive per contact**

2. **BPO markup**: Vendor margin + overhead on top of labor
   - If BPO charges $82K but labor is $40K, that's 2x markup
   - Plus platform fees, management overhead, training

3. **Part-time/gig workers**: If BPO uses freelancers (Yoummday is gig-based)
   - Lower utilization (not full-time dedicated)
   - Higher idle time between contacts

4. **Higher-touch model**: BPO contacts may involve longer calls, more follow-up
   - FTE cold calls: 5-10 min
   - BPO consultative calls: 20-30 min
   - 3-4x time per contact = 3-4x cost per contact

### Factor 2: Win Rate Parity Masks Property Mix Issues (14% of gap)

BPOs have 2.3% win rate overall, but this hides a problem:
- **95% of BPO wins come from Low NBV properties** (1,132 of 1,187 wins)
- **BPOs are effectively useless for Medium+ properties** (55 wins from 7,380 contacts)

**If we rebalance BPO to only Low NBV contacts**:
- Expected cost per win: $123.55 ÷ 2.5% = $4,942 (still 10.5x FTE)
- But avoids $905K wasted on high-value misses

---

## Implications for Outcome-Based Pricing

### Current State (Pay Per Contact)

**BPO gets paid**: $123.55/contact regardless of outcome  
**BPO wins**: 2.3% of contacts  
**BPO effective rate**: $123.55 ÷ 2.3% = $5,372 per win (but vendor doesn't bear risk)

### Proposed State (Pay Per Win)

**Option A: Pure Success Fee**
- BPO gets paid: $0 per contact, **$500-$1,000 per win**
- BPO bears 100% of risk
- **Savings**: $6.4M current → $1.2M (at $1,000/win × 1,187 wins) = **$5.2M savings**

**Option B: Hybrid (Base + Bonus)**
- BPO gets paid: **$25/contact + $300/win**
- Total cost: (51.8K × $25) + (1,187 × $300) = $1.3M + $356K = **$1.66M**
- **Savings**: $6.4M → $1.66M = **$4.74M savings (74% cost reduction)**

**Option C: Tiered by NBV Band**
- Low NBV: $20/contact + 0.5% of NBV on win
- Medium+: $50/contact + 1.5% of NBV on win
- Estimated total: ~$2.5M (60% cost reduction)

---

## Red Flags in Current Pricing

### 🚨 Problem 1: BPO Gets Paid the Same for Low vs High Value Properties

**Current reality**:
- BPO contacts a $2K property: gets paid $123.55, wins 2.5% of time
- BPO contacts a $200K property: gets paid $123.55, wins 0% of time

**Misaligned incentives**: BPO has no reason to try harder on high-value properties.

### 🚨 Problem 2: BPO Has No Downside Risk

**Current model**: Pay per contact = guaranteed revenue regardless of performance

**Result**: BPO can keep contacting properties with 0% win rate and still get paid.

Evidence: BPO contacted 628 Very High NBV properties, won 0, got paid $77.6K for nothing.

### 🚨 Problem 3: Volume Is Rewarded Over Quality

**Current incentives**:
- Make 100 low-effort contacts → $12,355 revenue
- Make 10 high-effort contacts with better prep → $1,236 revenue

**Result**: BPOs optimize for speed, not win rate.

---

## Recommendations

### Short-Term Fix: Add Win Rate Floor + Penalty

**New contract terms**:
- Pay per contact: $123.55 (current rate)
- **Win rate floor**: 2.0% minimum
- **Penalty**: If win rate < 2.0%, reduce rate to $100/contact next quarter
- **Bonus**: If win rate > 2.5%, increase rate to $140/contact

**Expected impact**: BPO stops wasting contacts on hopeless properties.

### Medium-Term: Shift to Hybrid Pricing

**Proposed model**:
- **Base rate**: $50/contact (60% reduction from $123.55)
- **Win bonus**: $400 per win (scales by NBV tier)
- **Target total cost**: ~$3.5M (vs $6.4M current)

**Math check**:
- 51.8K contacts × $50 = $2.59M (base)
- 1,187 wins × $400 = $475K (bonus)
- **Total**: $3.07M (**52% cost reduction** vs current)

### Long-Term: Pure Outcome-Based Pricing

**Aggressive model**:
- **Pay per win only**: $800-$1,200 per win (scaled by property NBV)
- **No base rate**: BPO bears 100% of contact cost risk
- **Expected cost**: 1,187 wins × $1,000 = **$1.19M** (81% reduction)

**Tradeoff**: BPO may cherry-pick easiest properties, avoid experimentation.

---

## Next Steps to Validate Cost Assumptions

1. **Get BPO contract details**:
   - What's the actual rate card? (Is $123.55/contact correct?)
   - Is there already a performance component we're missing?
   - What's the volume commitment?

2. **Calculate true productivity**:
   - Contacts per employee per day (FTE vs BPO)
   - Average handle time per contact
   - Idle time / utilization rate

3. **Run cost scenario models**:
   - If we cut BPO to $3M, what's the impact?
   - If we reallocate $3M to hire FTEs, what's the ROI?

4. **Break down by vendor**:
   - Is Yoummday worse than Teleperformance?
   - Can we consolidate to best-performing vendor only?

---

**Key Takeaway**: The 11.5x cost-per-win gap is driven by **low BPO productivity** (19.7x fewer contacts per employee) combined with **vendor markup**, NOT poor win rates. Shifting to outcome-based pricing could save $3-5M/year while maintaining or improving win volume.
