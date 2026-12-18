.PHONY: test smoke smoke-pytest

# Standard test suite (skips the e2e smoke unless SPYSHOOTER_RUN_E2E=1).
test:
	uv run pytest -q

# End-to-end smoke with a synthetic input and temporary SPYSHOOTER_HOME.
# The sampler reads the current process table into the temporary test data.
smoke:
	bash scripts/smoke_e2e.sh

# Equivalent direct pytest invocation.
smoke-pytest:
	SPYSHOOTER_RUN_E2E=1 uv run pytest -q tests/test_e2e_smoke.py

