# Support Desk Staffing: What the Incident Data Says

**For:** Dana Okafor (Director of Operations) and Priya Nair (Head of Support Desk)
**From:** Idiris Ismacil, Platform Team analyst
**Short answer:** six agents are just enough today, but not for long. Plan for **seven agents on weekdays, with the extra person covering 07:00 to 11:00**, before the quarterly business review.

> All data in this report is synthetic, generated to look like Harborlight's incident pattern. No real customer or employee information was used. The method is ready to run on real data; the numbers below show what it would produce.

## The question
Does the six-agent Support Desk need more people before the next quarterly business review, and if so, when and for which kinds of incidents?

## What we found
1. **Incidents are growing steadily.** Weekly volume rose from 591 to 781 over 16 weeks, about 13 more incidents every week (roughly 2% growth per week). A statistical test confirms this is a real trend, not random ups and downs (chance of seeing it by accident: less than 1 in 10,000). See `output/chart_weekly_volume.png`.
2. **Three categories make up most of the work.** Scanners and handhelds (30% of incidents), the dispatch app (22%) and printers and labels (20%) together account for 72% of incidents. See `output/chart_busiest_categories.png`.
3. **Network problems stay open the longest.** A typical network incident takes about 12 hours to close, and 1 in 10 takes more than 54 hours. A typical login problem closes in about 1.5 hours. See `output/chart_resolution_distribution.png`.

## How we got the number
Time to close is not the same as an agent's working time, so the staffing estimate uses the hands-on time per incident:

| Input | Value | Source |
| --- | --- | --- |
| Incidents in the busiest hour (weekdays, 08:00) | 11.0 per hour | Last 4 full weeks of data |
| Average hands-on time per incident | 22 minutes | Assumed per category (10 to 40 min), weighted by the category mix |
| Share of an agent's hour spent on incidents | 75% | Assumed (breaks, meetings, follow-ups take the rest) |

Agents needed = incidents per hour x hours of work per incident / share of the hour on incidents
= 11.0 x (22 / 60) / 0.75 = **5.4 agents**, rounded up to **6**.

Today's six agents cover the busiest hour, but with little room to spare (about 90% loaded).

## If volume grows 20%
At the current growth rate, a 20% increase arrives in about ten weeks.
13.1 incidents per hour x (22 / 60) / 0.75 = **6.4 agents**, rounded up to **7**.
At that volume, 08:00 to 10:00 needs more than six people on every weekday, and 07:00 is close to the limit.

## Assumptions and limits
- The data is synthetic. I planted the growth, the weekday and morning peaks, and the category differences, then checked that the analysis finds them. Real data could look different.
- Handling times (10 minutes for logins up to 40 minutes for network) are estimates. Priya's team should time a sample week; if the real average is 30 minutes instead of 22, today's peak already needs 7.3 agents.
- The six agents are assumed to work the weekday day shift. Evenings, nights and weekends, when volume is much lower, are not part of this estimate.
- Network incidents stay open long mostly because they wait on other teams, not because agents are working them.

## Recommendation
Hire or reassign **one additional agent (seven in total) before the quarterly business review**, scheduled on **weekdays from 07:00 to 11:00**, when incidents peak. Train that agent first on **scanners and handhelds and the dispatch app**, which together are over half of all incidents. Separately, ask the Platform Team to look at why **network incidents** stay open so long, because more agents will not shorten time spent waiting on other teams.
