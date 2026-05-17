.PHONY: all clean

CODEBASE = codebase.txt
ASK     = ./ask

all: action.plan.md

# ─── Phase 1 — FAN-OUT (parallel) ────────────────────────────────────────────

quality.md: $(CODEBASE)
	cat $< | $(ASK) "Review the following code for code quality. Focus on readability, structure, and code duplication. Output exactly 5 to 7 bullet points in the format: problem → fix" > $@

perf.md: $(CODEBASE)
	cat $< | $(ASK) "Review the following code for performance. Focus on bottlenecks and inefficiencies. Output exactly 5 to 7 bullet points in the format: issue → optimization" > $@

security.md: $(CODEBASE)
	cat $< | $(ASK) "Review the following code for security vulnerabilities and unsafe patterns. Output exactly 5 to 7 bullet points in the format: risk → mitigation" > $@

# ─── Phase 2 — LOCAL SUMMARIZATION (parallel) ────────────────────────────────

quality.sum.md: quality.md
	cat $< | $(ASK) "Compress the following code quality review to exactly 5 bullets. Keep only actionable items. Output plain bullet points." > $@

perf.sum.md: perf.md
	cat $< | $(ASK) "Compress the following performance review to exactly 5 bullets. Keep only actionable items. Output plain bullet points." > $@

security.sum.md: security.md
	cat $< | $(ASK) "Compress the following security review to exactly 5 bullets. Keep only actionable items. Output plain bullet points." > $@

# ─── Phase 3 — CONCAT REPORT (no LLM) ───────────────────────────────────────

concatenated.md: quality.sum.md perf.sum.md security.sum.md
	{ \
	  echo "## Code Quality"; \
	  cat quality.sum.md; \
	  echo ""; \
	  echo "## Performance"; \
	  cat perf.sum.md; \
	  echo ""; \
	  echo "## Security"; \
	  cat security.sum.md; \
	} > $@

# ─── Phase 4 — FAN-IN #1 (LLM Refine) ───────────────────────────────────────

refined.md: concatenated.md
	cat $< | $(ASK) "You are a senior code reviewer. The following report has three sections: Code Quality, Performance, and Security. Remove duplicate findings across sections. Keep only high-signal issues. Preserve the three section headings." > $@

# ─── Phase 5 — FAN-IN #2 (Final Action Plan) ─────────────────────────────────

action.plan.md: refined.md
	cat $< | $(ASK) "Generate a final Engineering Action Plan from the following code review. Title it '# Engineering Action Plan'. For each action include: priority (High / Medium / Low), effort estimate (Small / Medium / Large), and execution order number. Format as a markdown table or structured list." > $@

# ─── Utility ──────────────────────────────────────────────────────────────────

clean:
	rm -f quality.md perf.md security.md \
	      quality.sum.md perf.sum.md security.sum.md \
	      concatenated.md refined.md action.plan.md
