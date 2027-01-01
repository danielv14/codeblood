#!/usr/bin/env bash
# Makes a small made-up project to look at the app with: tools/demo/repo.sh DIR. In DIR/shop-api is `main`, and in DIR/split-totals a
# worktree with a branch to review, where something is committed, staged, changed and new. `gh` beside this file knows the same project.
set -euo pipefail
mkdir -p "${1:?"Say which folder."}"
cd "$1"
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=Alex GIT_AUTHOR_EMAIL=alex@example.com GIT_COMMITTER_NAME=Alex GIT_COMMITTER_EMAIL=alex@example.com
git init -q -b main shop-api
cd shop-api
git remote add origin https://github.com/acme/shop-api.git
mkdir -p src/services/invoices src/http test
cat > package.json <<'X'
{ "name": "shop-api", "type": "module", "scripts": { "test": "node --test" } }
X
cat > README.md <<'X'
# Shop API

Orders, payments and receipts.

- `src/http` answers requests
- `src/services` does the work
X
cat > src/services/invoices/lines.ts <<'X'
export interface Line {
  name: string
  price: number
  count: number
}

export const empty: Line[] = []
X
cat > src/services/payments.ts <<'X'
import type { Line } from "./invoices/lines"

// The sum is counted here and in the receipts.
export function charge(lines: Line[], discount = 0): number {
  let sum = 0
  for (const line of lines) {
    sum += line.price * line.count
  }
  return sum - discount
}
X
cat > src/services/receipts.ts <<'X'
import type { Line } from "./invoices/lines"
import { charge } from "./payments"

export function receipt(lines: Line[]): string {
  return lines.map((line) => `${line.count} x ${line.name}`).join("\n") + `\nTotal ${charge(lines)}`
}
X
cat > src/http/orders.ts <<'X'
import { charge } from "../services/payments"
import { receipt } from "../services/receipts"

export function post(body: { lines: { name: string; price: number; count: number }[] }) {
  return { charged: charge(body.lines), receipt: receipt(body.lines) }
}
X
printf 'import { charge } from "../src/services/payments"\n\ncharge([])\n' > test/payments.test.ts
git add . && git commit -qm "Orders, payments and receipts"
printf '\nA receipt is sent once.\n' >> README.md
git commit -qam "Say how often a receipt is sent"
# GitHub is played by a folder beside it, so that a fetch works too.
git clone -q --bare . ../origin.git
git config url."$(cd .. && pwd -P)/origin.git".insteadOf https://github.com/acme/shop-api.git
git fetch -q
git worktree add -q ../split-totals -b split-totals
cd ../split-totals
mkdir docs
cat > src/services/invoices/totals.ts <<'X'
import type { Line } from "./lines"

/** The only place that counts a sum. */
export function total(lines: Line[], discount = 0): number {
  return lines.reduce((sum, line) => sum + line.price * line.count, 0) - discount
}
X
cat > src/services/payments.ts <<'X'
import type { Line } from "./invoices/lines"
import { total } from "./invoices/totals"

export function charge(lines: Line[], discount = 0): number {
  return total(lines, discount)
}
X
git add . && git commit -qm "Split order totals from payments"
sed -i.bak 's/charge/total/g; s#"./payments"#"./invoices/totals"#' src/services/receipts.ts && rm src/services/receipts.ts.bak
git add src/services/receipts.ts
printf '\nexport const currency = "SEK"\n' >> src/services/invoices/totals.ts
printf '# Totals\n\nOne function counts them.\n' > docs/totals.md
