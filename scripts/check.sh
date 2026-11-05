#!/usr/bin/env bash
# One entry point for local and CI checks. Usage: scripts/check.sh [terraform|kubernetes|all]
# Needs: terraform, kubectl (for kustomize), checkov.
set -euo pipefail
cd "$(dirname "$0")/.."

scope="${1:-all}"

terraform_checks() {
  echo "== terraform fmt"
  terraform fmt -check -recursive

  echo "== platform stack: init, validate, test"
  terraform -chdir=stacks/platform init -backend=false -input=false >/dev/null
  terraform -chdir=stacks/platform validate
  terraform -chdir=stacks/platform test

  for env in dev stage prod; do
    echo "== env $env: init, validate"
    terraform -chdir="envs/$env" init -backend=false -input=false >/dev/null
    terraform -chdir="envs/$env" validate
  done

  echo "== checkov on the stack and environments"
  checkov -d stacks --quiet --compact --framework terraform
  checkov -d envs --quiet --compact --framework terraform
}

kubernetes_checks() {
  out="$(mktemp -d)"
  for env in dev stage prod; do
    echo "== render overlay $env"
    kubectl kustomize "gitops/overlays/$env" > "$out/$env.yaml"
  done
  echo "== checkov on rendered manifests"
  checkov -d "$out" --framework kubernetes --quiet --compact
  rm -rf "$out"
}

case "$scope" in
  terraform)  terraform_checks ;;
  kubernetes) kubernetes_checks ;;
  all)        terraform_checks; kubernetes_checks ;;
  *) echo "usage: $0 [terraform|kubernetes|all]"; exit 2 ;;
esac
echo "ALL CHECKS PASSED ($scope)"
