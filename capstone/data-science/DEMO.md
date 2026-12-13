# 5-Minute Demo Script

Record VS Code (Remote-SSH terminal on the VM) with the terminal font enlarged (Ctrl + =). Before recording, run `clear` and `cd ~/inet4031-ismac003-gif`.

| Time | Show | Say |
| --- | --- | --- |
| 0:00-0:30 | `cat capstone/data-science/report.md \| head -8` | "I'm Idiris Ismacil. I took the Applied Data Science track. Dana Okafor has to decide whether the six-agent Support Desk needs more people before the quarterly business review. My answer is seven agents, with the extra person on weekday mornings. Here is how I got there and how you can check it." |
| 0:30-1:15 | `head -3 capstone/data-science/data/generated.csv` then `sed -n '/What I planted/,/Limits/p' capstone/data-science/DATA.md` | "The tickets table has no category or resolution time, so I generate a synthetic dataset with a fixed seed: 11,649 incidents over 120 days, five categories. I planted 2% weekly growth, weekday and morning peaks, and different resolution times, so I can check that the analysis finds them." |
| 1:15-2:15 | `./capstone/data-science/run_pipeline.sh` | "One command regenerates everything: the dataset with the same hash every time, the quality check against criterion 1, three analysis CSVs, three charts, a statistical test and the staffing numbers." |
| 2:15-3:00 | `cat capstone/data-science/output/stats.txt`, then open the three PNGs from the VS Code explorer | "Incidents grow by about 13 a week, and the regression p-value is under 0.0001, so it is a real trend. Scanners, dispatch and printers are 72% of the work. Network incidents stay open longest: a median of 12 hours." |
| 3:00-3:45 | `cat capstone/data-science/output/staffing.csv` | "Busiest hour is 08:00 with 11 incidents. At 22 minutes of hands-on time and 75% utilization, that needs 5.4 agents, so six is just enough. With 20% growth, about ten weeks away, it needs 6.4, so seven." |
| 3:45-4:30 | `./capstone/data-science/collect-evidence.sh` | "The evidence script checks 20 controls in under 5 minutes and writes a dated folder: reproducibility, no personal data, no secrets in git, branch protection, non-root containers, the database network policy. C-20 is an accepted risk: there is no default-deny policy yet, and it's in my risk register." |
| 4:30-5:00 | `head -20 capstone/data-science/RISK-REGISTER.md` | "The risk register scores ten risks before and after mitigation; total risk dropped from 132 to 70. The biggest one left is that backups live on the same VM. Everything is in my repo and was merged through pull requests that passed the gate. Thank you." |
