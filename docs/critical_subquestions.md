# Critical-thinking sub-questions

Audit follow-ups for the PSNI collision project. These test the headline finding; they are not all dashboard questions.

1. **Fatalities or serious injuries?** Fatal casualties fell (210 → 196) while serious casualties rose (2,141 → 2,885); the KSI rise is driven by recorded serious injuries. Is that plausible, or could reporting/classification explain it?
2. **Numerator or denominator?** KSI casualties rose 31.1% while slight casualties fell 21.9% (25,961 → 20,277). Quantify how much of the KSI-share rise comes from each side.
3. **More KSI collisions or more KSI casualties per collision?** KSI collisions rose 1,960 → 2,585 (+31.9%) while KSI casualties per KSI collision stayed roughly 1.20 → 1.19.
4. **Does it survive a pre-pandemic comparison?** Compare 2016–2019 with 2022–2025, or exclude 2020–2021; does the KSI-share effect still dominate?
5. **One year or one boundary choice?** Drop 2025, drop 2021, and vary adjacent windows; record the range of volume and share effects.
6. **Does road-user grouping drive it?** Test alternative groupings using casualty vehicle type (`c_vtype`) as well as casualty class. Pillion passengers (`c_class = 2`) belong with motorcycle occupants.
7. **All groups or a few?** KSI share rose in every group: driver 5.8 → 10.0%, vehicle passenger 5.7 → 8.9%, motorcycle occupants 32.1 → 44.4%, pedestrian 21.8 → 31.1%, pedal cyclist 17.1 → 30.1%. For change attribution, separate casualty-mix effects from within-group KSI-share effects.
