# Final Sprint Retrospective

## Individual Reflection
Track: Applied Data Science (Local VM, individual). Idiris Ismacil.

**What went well.** Planting a known signal in the generator and then recovering it was the most useful decision of the sprint. Because I knew the data should grow about 2% a week, I could tell that the regression result (+13 incidents per week, about 1.9%) was the analysis working, not a coincidence. Seeding everything also paid off: the evidence script can prove the numbers are reproducible instead of asking anyone to trust them.

**What was hard.** Two problems had nothing to do with data science. PyPI timed out on my VM, so I documented an apt fallback, and a setup block switched me back to master, so my first commit landed on the wrong branch. Both are now in the gap log and the RUNBOOK, which is exactly what the rebuild exercise is for.

**What I would do differently.** I would measure real handling time before building the staffing model. The recommendation is only as good as the 22-minute assumption, and the report shows that 30 minutes would already change today's answer.

**What I learned.** A recommendation for a non-technical sponsor is a translation exercise: Dana needs a number, the hours it applies to, and the assumptions that could change it, on one page. The control matrix and evidence script taught me that "it works" is a claim, and a dated evidence folder is the proof.
