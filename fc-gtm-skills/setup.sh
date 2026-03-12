#!/bin/bash
# Flowcode GTM Skills Setup
# Installs stock goose-skills and symlinks custom Flowcode skills
# Usage: ./setup.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_SKILLS_DIR="$HOME/.claude/skills"

echo "=== Flowcode GTM Skills Setup ==="
echo ""

# Phase 1: Core skills (Apollo + HubSpot only)
PHASE1_SKILLS=(
  apollo-lead-finder
  icp-identification
  icp-persona-builder
  lead-qualification
  contact-cache
  battlecard-generator
  competitive-pricing-intel
  company-current-gtm-analysis
  email-drafting
  content-repurposer
  customer-story-builder
  feature-launch-playbook
  brand-voice-extractor
  meeting-brief
  sales-call-prep
  brainstorming-partner
)

# Phase 2: Additional skills
PHASE2_SKILLS=(
  competitive-strategy-tracker
  competitor-content-tracker
  content-brief-factory
  topical-authority-mapper
  seo-opportunity-finder
  funding-signal-outreach
  hiring-signal-outreach
  leadership-change-outreach
  champion-move-outreach
  inbound-lead-enrichment
  inbound-lead-qualification
  inbound-lead-triage
)

# Phase 3: Requires Apify + outreach tool
PHASE3_SKILLS=(
  job-posting-intent
  signal-scanner
  linkedin-commenter-extractor
  competitor-post-engagers
  pain-language-engagers
  reddit-scraper
  review-scraper
  linkedin-job-scraper
  cold-email-outreach
  setup-outreach-campaign
  outbound-prospecting-engine
  signal-detection-pipeline
  seo-content-engine
  competitor-monitoring-system
)

install_skills() {
  local label="$1"
  shift
  local skills=("$@")

  echo "--- Installing $label skills ---"
  for skill in "${skills[@]}"; do
    echo "  Installing: $skill"
    npx goose-skills install "$skill" 2>/dev/null || echo "  Warning: Failed to install $skill (may not exist yet)"
  done
  echo ""
}

# Install Phase 1 (always)
install_skills "Phase 1 (core)" "${PHASE1_SKILLS[@]}"

# Ask about Phase 2
read -p "Install Phase 2 skills (competitive monitoring, content, signals)? [y/N] " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
  install_skills "Phase 2" "${PHASE2_SKILLS[@]}"
fi

# Ask about Phase 3
read -p "Install Phase 3 skills (requires Apify + outreach tool)? [y/N] " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
  install_skills "Phase 3" "${PHASE3_SKILLS[@]}"
fi

# Symlink custom Flowcode skills
echo "--- Symlinking custom Flowcode skills ---"
CUSTOM_SKILLS_DIR="$SCRIPT_DIR/custom-skills"

for skill_dir in "$CUSTOM_SKILLS_DIR"/*/; do
  skill_name=$(basename "$skill_dir")
  target_dir="$CLAUDE_SKILLS_DIR/$skill_name"
  mkdir -p "$target_dir"
  ln -sf "$skill_dir/SKILL.md" "$target_dir/SKILL.md"
  if [ -f "$skill_dir/skill.meta.json" ]; then
    ln -sf "$skill_dir/skill.meta.json" "$target_dir/skill.meta.json"
  fi
  echo "  Linked: $skill_name"
done
echo ""

# Check for .env
if [ ! -f "$CLAUDE_SKILLS_DIR/.env" ]; then
  if [ -f "$SCRIPT_DIR/.env.example" ]; then
    cp "$SCRIPT_DIR/.env.example" "$CLAUDE_SKILLS_DIR/.env.example"
    echo "Copied .env.example to $CLAUDE_SKILLS_DIR/.env.example"
    echo "IMPORTANT: Fill in your API keys in $CLAUDE_SKILLS_DIR/.env"
  fi
fi

echo "=== Setup complete ==="
echo ""
echo "Next steps:"
echo "  1. Copy .env.example to .env and fill in API keys"
echo "  2. Run a smoke test: use battlecard-generator against Uniqode"
echo "  3. Test Apollo config: use apollo-lead-finder with flowcode-icp-cpg.json"
