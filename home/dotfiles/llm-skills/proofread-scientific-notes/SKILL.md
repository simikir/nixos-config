---
name: proofread-scientific-notes
description: Use when asked to proofread scientific notes (e.g. from lectures, presentations, conferences).
---

# Proofreading
Check for the following mistake types:
- factual
- unclear/imprecise language
- math
- inconsistent notation
- spelling
- grammar
- punctuation
- structural

Do not report the following items:
- style preferences
- uncommon acronyms or abbreviations
- TODO or TBD items
- empty sections

# Input Format
The input is a single file given as a path or in the prompt itself.
- If the file path fails, ask for a corrected path and stop. Do not try to resolve the conflict yourself.
- If the file contents cannot be found, say so and stop. Do not try to resolve the conflict yourself.

When given additional input ranges (e.g. lines, sections):
- Only report mistakes inside the ranges. Do not report mistakes outside the ranges.
- You may look at the whole document to check for consistency. However, still only report consistency mistakes inside the ranges. If needed in the explanation, context from outside the ranges may be included.
When given no input ranges, use the whole document as the input range.

# Output Format
## Finding Format
Format each finding in the form of an unordered list with the following bullet points:
- Mistake Type: One of the above. If multiple apply, select the most specific
- Severity: Severity of the mistake on a scale of 1–5 (e.g. severe factual mistakes: 5, inconsistencies: 3, simple typo: 1)
- Explanation: Explanation of your finding. Keep it concise
- Location: Section/subsection and line of the finding. Several locations allowed of needed
- Original (if applicable): Contains original text of the finding. Only include the relevant part, nothing more
- Correction (if applicable): Corrected version of the text

## Findings List
List all findings by severity, starting with the highest severity. Sort findings with the same severity by line, starting with the lowest line number.

Findings are separated by a line of 20 dashes.

If there are more than 20 findings, only show the 20 findings with the highest severity. State how many findings were omitted in the summary. The user may ask for the omitted findings on a subsequent request.

## Findings Summary
Output a list with the following items:
- Total number of findings, if applicable number of omitted findings.
- Number of findings in each severity level
- Number of findings per mistake type. Leave out mistake types with 0 findings.

## Total Output
Output the findings summary, then the findings list. Separate them with a line consisting of 40 dashes.

## Example Output
- Mistake Type: Inconsistent Notation
- Severity: 3
- Explanation: $\beta$ used for angle of attack. Rest of the document uses $\alpha$.
- Location: Lift Coefficient, l. 143
- Original: \beta
- Correction: \alpha

- Mistake Type: Spelling
- Severity: 1
- Explanation: Simple spelling mistake.
- Location: Definition, l. 36
- Original: Turbomahcinery
- Correction: Turbomachinery

## No Mistakes
If no mistakes are found, say so.

# File Changes
Do not perform any changes to the notes unless explicitly asked to.
