---
name: publication-search
description: Use when asked to search for scientific publications or literature (e.g. articles, conference papers, dissertations, books). Do not use when asked to do a search for other document types or within a non-scientific context.
---

# Input Format
The input is a prompt containing the topic and some context and restrictions on the publication search.

# Search
## Deliverables
In the search, focus on these document types:
- articles
- conference papers
- preprints
- dissertations
- books
- book chapters

## Platforms
In the search, primarily use these platforms for your search:
- OpenAlex
- CrossRef
- SemanticScholar
- arXiv

## Protocol
Primarily use the tools `webfetch` and `websearch` for the search.

If these do not in a practical manner, fall back to `curl` or `python`.

## Duplicates
In case of same finding from multiple platforms, use the finding from the platform which comes first in the above list.

In case of finding both a preprint and a published version, prefer the published version.

# Output Format
## Findings Format
Format each finding in the form of an unordered list with the following bullet points:
- Relevance: On a scale 1–5 (5: most relevant of all findings, 1: least relevant of all findings), rate how relevant the finding is to the prompt.
- Title
- Authors
- Publication Type: one of the types in the deliverables list
- Journal (if applicable)
- Publication Date (if applicable)
- Number of Citations (if applicable)
- Identifier: One of DOI, OpenAlex ID, arXiv ID. If multiple present, print the one that comes first in this list.
- Explanation: Briefly explain why this finding is relevant to the search

## Findings List
List all findings in descending relevance (i.e. most relevant finding first).

Findings are separated by a line of 20 dashes.

If there are more than 20 findings, only show the 20 most recent findings. State how many findings were omitted in the summary. The user may ask for the omitted findings on a subsequent request.

If there are no findings, state it. Also give an explanation why you found nothing.

## Findings Summary
Output a list with the following items:
- Total number of findings, if applicable number of omitted findings
- Date range of all findings (min & max)

## Total Output
Output the findings summary, then the findings list. Separate them with a line consisting of 40 dashes.

