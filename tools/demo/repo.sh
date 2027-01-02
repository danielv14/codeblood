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

# What GitHub has of pull request 42: the same commit and one more, in a folder of its own, so that nothing here looks pushed.
git worktree add -q --detach ../pushed HEAD
cd ../pushed
mkdir -p src/services/refunds
cat > src/services/refunds/refund.ts <<'Y'
import type { Line } from "../invoices/lines"
import { total } from "../invoices/totals"

/** What is paid back for the lines that were returned. */
export function refund(lines: Line[], returned: string[], discount = 0): number {
  const back = lines.filter((line) => returned.includes(line.name))
  return Math.min(total(back), total(lines, discount))
}
Y
cat > src/services/receipts.ts <<'Y'
import type { Line } from "./invoices/lines"
import { total } from "./invoices/totals"

export function receipt(lines: Line[], discount = 0): string {
  return lines.map((line) => `${line.count} x ${line.name}`).join("\n") + `\nTotal ${total(lines, discount)}`
}
Y
cat > test/totals.test.ts <<'Y'
import { strict as assert } from "node:assert"
import { test } from "node:test"
import { total } from "../src/services/invoices/totals"

test("a discount is taken off once", () => {
  assert.equal(total([{ name: "Cup", price: 50, count: 2 }], 10), 90)
})
Y
cat > src/http/orders.ts <<'Y'
import { charge } from "../services/payments"
import { receipt } from "../services/receipts"

type Body = { lines: { name: string; price: number; count: number }[]; discount?: number }

export function post(body: Body) {
  return { charged: charge(body.lines, body.discount), receipt: receipt(body.lines, body.discount) }
}
Y
printf '\nA discount is taken off the total once, in `src/services/invoices/totals.ts`.\n' >> README.md
git add . && git commit -qm "Count refunds and receipts the same way"
git push -q origin HEAD:refs/pull/42/head
cd ..
git -C shop-api worktree remove pushed
