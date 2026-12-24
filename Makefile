.PHONY: check scripts links secrets

# Everything runs on your own computer, nothing on GitHub Actions.
check: scripts links secrets

scripts:
	shellcheck tools/*.sh

links:
	lychee --offline --include-fragments --no-progress '**/*.md'

secrets:
	betterleaks git --redact .
