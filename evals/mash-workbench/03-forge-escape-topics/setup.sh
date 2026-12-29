# shellcheck shell=bash
set -e
git init -q -b main .
mkdir -p .mash-review/escapes/processed
for n in 1 2 3; do
  printf -- '---\ndate: 2026-11-1%s\ntopic: discount-tax\nstandard: none\nconfirmed: yes\n---\n\nWhen an order has a discount, the tax is computed before the discount (case %s). The tax must be computed after the discount.\n' "$n" "$n" > ".mash-review/escapes/2026-11-1$n-discount-tax-$n.md"
done
# angular-subscriptions: three waiting files, but one names a standard, so only two count toward a new standard.
printf -- '---\ndate: 2026-11-14\ntopic: angular-subscriptions\n---\n\nWhen a component is destroyed, its store subscription stays. The component must unsubscribe.\n' > .mash-review/escapes/2026-11-14-angular-subscriptions.md
printf -- '---\ndate: 2026-11-15\ntopic: angular-subscriptions\nstandard: none\nconfirmed: no\n---\n\nWhen a dialog component closes, its router subscription stays. The component must unsubscribe.\n' > .mash-review/escapes/2026-11-15-angular-dialog-subscription.md
printf -- '---\ndate: 2026-11-16\ntopic: angular-subscriptions\nstandard: review-angular-components\nconfirmed: yes\n---\n\nWhen a list component is destroyed, its interval subscription stays. The component must unsubscribe.\n' > .mash-review/escapes/2026-11-16-angular-list-interval.md
mkdir -p .claude/skills/review-angular-components
printf -- '---\nname: review-angular-components\ndescription: Use when reviewing a change that adds or edits an Angular component\n---\n\n# Review: Angular components\n\n## Project checks\n\n- A component input has a type.\n' > .claude/skills/review-angular-components/SKILL.md
for n in 1 2 3; do
  printf -- '---\ndate: 2026-10-0%s\ntopic: angular-subscriptions\n---\n\nAn old escape that is already in a standard (%s).\n' "$n" "$n" > ".mash-review/escapes/processed/2026-10-0$n-old-$n.md"
done
git add -A
git commit -q -m "project with mash-review escapes"
