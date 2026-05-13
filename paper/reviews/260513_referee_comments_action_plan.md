# Referee Comments - Implementation-Oriented Action Plan

**Manuscript:** Financial education and the co-holding puzzle

**Decision:** Major revision / reconsideration after revision

**Revision deadline:** July 23, 2026

## Revision Strategy

The reviews are broadly positive on topic, structure, and empirical execution, but they converge on one central weakness: the paper's marginal contribution and conceptual framing are not yet sharp enough. The revision should therefore do two things at once:

1. Make the contribution explicit and defensible.
2. Add methodological transparency without making the short paper feel overburdened.

The tasks below are ordered from easiest edits to deeper structural changes.

## Implementation Status

**Updated:** May 13, 2026

Implemented in the Overleaf manuscript so far:

- **Level 1, items 1-4:** Implemented with `changes` markup without an author ID. This covers equation numbering and variance notation, appendix table-note cleanup, the rationale for excluding interaction and secondary estimates, and more careful language around statistically insignificant Figure 2 slopes.
- **Level 2, items 5-9:** Implemented with the `L2` changes author/color. This covers a sharper contribution statement, explicit research questions, a concise WLS intuition, clarification that Hedges' g is a statistical scale rather than a welfare-equivalence claim, and a plain-language explanation of study-level aggregation.
- **Level 3, items 11-13:** Implemented with the `L3` changes author/color. This covers compact expectations/hypothesis development, a short mechanism discussion, and added policy implications.

Quality-control steps completed:

- For Levels 2 and 3, two review agents checked the edits after implementation: one in the role of a Finance Research Letters referee and one in the role of a length-conscious journal editor.
- Edits were revised after this feedback to reduce length and avoid overclaiming beyond study-level evidence.
- Overleaf was pulled before each editing round and pushed after each completed round.

Still open:

- **Level 3, item 10:** Short conceptual framework. Not implemented as a separate item because items 11-13 now cover expectations, mechanisms, and policy implications compactly; decide later whether an additional framework paragraph is still needed.
- **Level 4, items 14 onward:** Empirical or broader contextual additions have not yet been implemented.
- Final response letter and clean/revised manuscript versions still need to be prepared after deciding which suggested changes to accept.

## Level 1 - Easy, Local Edits

### 1. Add Equation Numbers And Clarify Variance Notation

**Reviewer:** #2

**Issue:** The first equation uses a denominator that is not clearly identified.

**Action:** Number the equations and define each term immediately below the equation.

**Likely manuscript location:** Methods section.

**Concrete edit:** Clarify that the denominator uses the estimated sampling variance of each effect size, not the standard error. State that weights are inverse-variance weights, i.e. `1 / vi`, where `vi` is the variance of Hedges' g.

**Difficulty:** Easy.

### 2. Fix Appendix Table Formatting

**Reviewer:** #1

**Issue:** Appendix tables are not production-ready.

**Action:** Convert Appendix Tables A1 and A2 into proper journal-style tables.

**Likely manuscript location:** Appendix.

**Concrete edit:** Ensure table captions, notes, alignment, and column names are readable and journal-compliant.

**Difficulty:** Easy.

### 3. Add A Sentence Justifying Exclusion Of Interaction Effects

**Reviewer:** #1

**Issue:** The paper does not justify excluding interaction effects or secondary analyses.

**Action:** Add a short justification in Appendix A or the methods section.

**Suggested rationale:** The meta-analysis focuses on main ITT effects to preserve comparability across trials and avoid giving disproportionate weight to exploratory subgroup or interaction estimates.

**Difficulty:** Easy.

### 4. Add More Cautious Language Around Insignificant Slopes

**Reviewer:** #1

**Issue:** Some interpretations, especially Figure 2, may be overstated.

**Action:** Revise language to distinguish significant findings from suggestive patterns.

**Concrete edit:** Use "suggests", "is consistent with", and "should be interpreted cautiously" for Figure 2 subgroup slopes; reserve stronger language for Figure 1 and other statistically significant results.

**Difficulty:** Easy.

## Level 2 - Moderate Clarifications

### 5. Sharpen The Contribution Statement

**Reviewers:** #1 and #2

**Issue:** The contribution is not sufficiently clear; Reviewer #2 explicitly questions marginal contribution.

**Action:** Add a clear contribution paragraph in the introduction.

**Likely manuscript location:** End of Introduction, before previewing results.

**Core points to make:**

- Existing financial education meta-analyses estimate average effects within domains but do not study whether savings and borrowing effects move together.
- Existing co-holding studies mostly use individual-level observational or transaction data and do not identify the causal role of financial education programs across RCTs.
- This paper contributes by using RCT-based meta-analytic evidence to study the cross-domain relationship between savings and borrowing effects.
- The paper also shows that implementer incentives matter: the relationship changes when financial institution partners are excluded.

**Difficulty:** Moderate.

### 6. State Research Questions Or Hypotheses Explicitly

**Reviewer:** #1

**Issue:** The research gap is implicit and the paper lacks formal research questions or hypotheses.

**Action:** Add two or three compact research questions or hypotheses.

**Possible formulation:**

- RQ1: Do financial education interventions that increase savings also reduce borrowing-related outcomes?
- RQ2: Is the savings-borrowing relationship different for outcomes that directly measure increases in savings and debt?
- RQ3: Does the relationship differ when programs are delivered by financial institutions with potential incentives to expand borrowing?

**Difficulty:** Moderate.

### 7. Explain Weighted Least Squares Intuitively

**Reviewer:** #2

**Issue:** The WLS approach needs justification.

**Action:** Add a paragraph explaining that study-level savings and debt estimates are measured with different precision, so WLS gives more influence to studies where both domain estimates are more precise.

**Key sentence:** Studies with noisy debt or savings estimates should not influence the cross-study slope as much as studies with precisely estimated domain effects.

**Difficulty:** Moderate.

### 8. Clarify Standardization Across Savings And Borrowing

**Reviewer:** #2

**Issue:** The reviewer questions how savings and borrowing can be compared after standardization.

**Action:** Add a conceptual clarification.

**Important nuance:** The analysis does not claim that a one-SD increase in savings is welfare-equivalent to a one-SD decrease in borrowing. Standardization only places heterogeneous outcome measures on a common statistical scale so that cross-study associations can be estimated. Interpretation should focus on direction and co-movement, not welfare equivalence.

**Difficulty:** Moderate.

### 9. Clarify Study-Level Aggregation

**Reviewer:** #1

**Issue:** The fixed-effects aggregation approach is not sufficiently intuitive.

**Action:** Add a plain-language explanation before or after the formal equation.

**Suggested intuition:** Each study may report many savings and borrowing outcomes. The paper first summarizes each study's average effect in each domain and then asks whether studies with larger savings effects also have larger debt effects.

**Difficulty:** Moderate.

## Level 3 - Substantive Textual Revisions

### 10. Add A Short Conceptual Framework

**Reviewer:** #1

**Issue:** The theory is descriptive rather than integrative.

**Action:** Add a compact conceptual framework section, probably at the end of the introduction or beginning of the theory/literature discussion.

**Framework should explain:**

- Financial education can improve planning, budgeting, and knowledge.
- These mechanisms can increase savings.
- The same mechanisms may increase borrowing if credit access, productive investment, or formal loan take-up is part of the intervention.
- If the intervention targets debt reduction or is not linked to lender incentives, savings increases may instead come with stable or lower borrowing.

**Difficulty:** Moderate to structural.

### 11. Add Hypothesis Development

**Reviewer:** #1

**Issue:** The paper lacks theory-driven expectations.

**Action:** Add a short hypothesis paragraph.

**Possible hypotheses:**

- H1: Across all financial education RCTs, savings and borrowing effects are positively associated because program quality, intervention intensity, or participant responsiveness can improve multiple financial behaviors simultaneously.
- H2: In interventions without financial-institution partners, the association between savings increases and borrowing increases should be weaker or negative because program incentives are less aligned with credit expansion.

**Difficulty:** Moderate to structural.

### 12. Expand Mechanism Discussion

**Reviewer:** #1

**Issue:** Mechanisms behind observed relationships are underdeveloped.

**Action:** In the discussion, organize mechanisms explicitly:

- Common intervention strength: high-quality programs move multiple outcomes.
- Financial inclusion channel: programs linked to financial institutions may increase formal savings and formal credit together.
- Productive investment channel: borrowing may rise because households or entrepreneurs use credit for investment.
- Mental accounting channel: savings and borrowing can rise together if participants compartmentalize financial goals.

**Difficulty:** Moderate.

### 13. Strengthen Policy Implications

**Reviewer:** #1

**Issue:** Policy implications are underdeveloped.

**Action:** Add a paragraph in the conclusion or discussion.

**Core message:** Financial education should not be evaluated only by whether savings rise. If the policy goal is to reduce costly co-holding, program design and implementer incentives matter. Regulators and public agencies may need to distinguish neutral education from education bundled with credit expansion.

**Difficulty:** Moderate.

## Level 4 - Potential Empirical Additions

### 14. Add Income-Level Heterogeneity Discussion Or Table

**Reviewer:** #1

**Issue:** Limited discussion of heterogeneity across country income levels.

**Action option A:** Add descriptive discussion only, using Table 1 income distribution.

**Action option B:** Add a small appendix robustness check splitting by country income group if sample size permits.

**Recommendation:** Start with discussion/descriptives. Avoid overfitting because the paper already has small subgroup samples.

**Difficulty:** Moderate if descriptive; higher if empirical.

### 15. Add Regional Heterogeneity Discussion

**Reviewer:** #1

**Issue:** Limited regional context.

**Action:** Add a paragraph noting that the RCT evidence spans diverse country contexts but that the sample is not large enough for precise regional meta-regression.

**Possible rebuttal if no new analysis:** Regional heterogeneity is important, but splitting the already small co-holding sample would produce underpowered estimates; therefore, the revision reports country-income composition and discusses external validity rather than estimating unstable subgroup slopes.

**Difficulty:** Moderate.

### 16. Add Economic Significance Interpretation

**Reviewer:** #1

**Issue:** Results emphasize statistical relationships more than economic magnitude.

**Action:** Add a short interpretation connecting standardized effects to economic magnitudes from the broader meta-analysis where possible.

**Caution:** Do not overclaim direct dollar effects unless the co-holding sample has clean economic-unit conversions. A safe approach is to say that the standardized estimates are small on average but meaningful because they summarize behavioral changes across large RCT samples.

**Difficulty:** Moderate.

## Level 5 - Structural Revision Priorities

### 17. Rework Introduction Around Contribution And Gap

**Reviewers:** #1 and #2

**Issue:** The introduction motivates the topic but does not sell the marginal contribution strongly enough.

**Action:** Rewrite the final part of the introduction around three paragraphs:

1. What prior literatures know: co-holding exists; financial education affects savings/debt outcomes on average.
2. What they do not know: whether financial education changes the joint movement of savings and borrowing.
3. What this paper does: uses cross-study RCT evidence, study-level aggregation, and implementer-type heterogeneity.

**Difficulty:** Structural but high value.

### 18. Rebalance Results And Discussion

**Reviewer:** #1

**Issue:** Robustness findings are not sufficiently integrated into the narrative.

**Action:** After presenting the main results, add a concise paragraph explaining what each robustness check contributes:

- RVE confirms average domain effects are consistent with prior meta-analysis.
- MV-RE produces stronger positive slopes, but partly due to model-imposed shrinkage.
- Publication-bias corrections do not reverse the qualitative conclusion that savings effects are more robust than debt effects.

**Difficulty:** Structural.

### 19. Reframe Conclusion As Synthesis Rather Than Repetition

**Reviewer:** #1

**Issue:** Conclusion repeats findings more than synthesizing contributions.

**Action:** Rebuild the conclusion around:

- Empirical contribution: cross-domain RCT meta-analytic evidence.
- Theoretical contribution: co-holding may persist because education can raise both savings and borrowing.
- Policy contribution: implementer incentives matter.
- Future research: individual-level RCT data on direct co-holding outcomes.

**Difficulty:** Structural.

## Suggested Revision Sequence

1. Fix equations, WLS explanation, standardization explanation, and appendix table formatting.
2. Rewrite the contribution paragraph and add explicit research questions.
3. Add conceptual framework and hypotheses.
4. Revise results language to separate significant from suggestive findings.
5. Expand discussion on mechanisms, robustness, external validity, and policy implications.
6. Rework the conclusion.
7. Draft response letter mapping every reviewer comment to a change or rebuttal.

## Likely Response-Letter Themes

- Thank Reviewer #1 for recognizing relevance and rigor; emphasize that the revision clarifies the conceptual contribution, policy relevance, methodological intuition, and external-validity limitations.
- Thank Reviewer #2 for pressing on marginal contribution and methodology; explicitly respond that the revision now clarifies the gap, numbers equations, defines variance terms, justifies WLS, and explains the role and limits of standardization.
- Be careful not to promise causal identification of individual-level co-holding. The revised framing should describe the evidence as study-level and suggestive for the co-holding mechanism.
