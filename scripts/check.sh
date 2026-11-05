#!/usr/bin/env bash
# One entry point for local and CI checks. Needs: terraform, checkov.
# Expects the module library checked out next to this repo as ../Sourabh_tf (see docs/adr/0002).
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== terraform fmt"
terraform fmt -check -recursive

for stack in stacks/platform stacks/product; do
  echo "== $stack: init, validate, test"
  terraform -chdir="$stack" init -backend=false -input=false >/dev/null
  terraform -chdir="$stack" validate
  terraform -chdir="$stack" test
done

for dir in envs/dev envs/stage envs/prod products/*/dev products/*/stage products/*/prod; do
  echo "== $dir: init, validate"
  terraform -chdir="$dir" init -backend=false -input=false >/dev/null
  terraform -chdir="$dir" validate
done

echo "== checkov on stacks, environments and products"
checkov -d stacks --quiet --compact --framework terraform
checkov -d envs --quiet --compact --framework terraform
checkov -d products --quiet --compact --framework terraform

echo "ALL CHECKS PASSED"
