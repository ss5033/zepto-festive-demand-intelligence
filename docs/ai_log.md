# AI Usage Log — Zepto Festive Demand Plan

## 1. Purpose of AI Usage

I used ChatGPT as a support tool while working on this project. It helped me understand the project requirements, organise the SQL tasks, check Python calculations, and build the spreadsheet formulas.

I reviewed the suggestions, ran the queries and code myself, checked the outputs, and made corrections wherever required.

## 2. Prompt Structure

**Task:** Help me complete a festive demand planning project using SQL, Python and spreadsheets.

**Context:** The project uses 88 weeks of historical sales data, 20 existing SKUs, supplier commitments and a new launch SKU.

**Constraints:**
- Use the provided dataset and preserve its original values.
- Follow the specified calculation methods.
- Use SQLite and Python for the analysis.
- Validate Python results against SQL results.
- Keep the final spreadsheet calculations traceable.
- Explain each step clearly so I can understand and verify it.

**Format:** Provide executable SQL and Python code, spreadsheet formulas, expected validation checks, and concise project documentation.

## 3. Draft Issues and Improvements

**Issue 1: Category gap calculation**

An initial spreadsheet formula used the wrong subtraction direction. This could reverse the interpretation of surplus and shortage.

**Improvement:** I clarified that the gap must be calculated as committed quantity minus planned quantity. I corrected the formula and verified the category totals.

**Issue 2: Decision memo writing style**

The first memo draft sounded too formal and corporate rather than reflecting my own understanding of the analysis.

**Improvement:** I requested simpler, student-written language while retaining the actual findings, numerical evidence and practical recommendations.

## 4. Validation and Manual Checks

- Verified the database record counts and expected project
