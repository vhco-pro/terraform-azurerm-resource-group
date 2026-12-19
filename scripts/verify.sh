#!/usr/bin/env bash
set -euo pipefail

cd -- "$(git rev-parse --show-toplevel)"
repo=$PWD
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

require_version() {
  local tool=$1 actual=$2 expected
  expected=$(awk -v tool="$tool" '$1 == tool { print $2 }' .tool-versions)
  if [[ $actual != "$expected" ]]; then
    printf '%s %s is required, found %s.\n' "$tool" "$expected" "$actual" >&2
    exit 1
  fi
}

case ${1:-} in
  ''|--repository-only) ;;
  *) printf 'Usage: %s [--repository-only]\n' "$0" >&2; exit 2 ;;
esac
(( $# <= 1 )) || exit 2

require_version terraform-docs "$(terraform-docs --version | awk '{sub(/^v/, "", $3); print $3}')"
require_version gitleaks "$(gitleaks version)"
require_version actionlint "$(actionlint -version | awk 'NR == 1 {sub(/^v/, ""); print}')"

actionlint
git ls-files --deduplicate -z | tar --no-recursion --null -T - -cf "$scratch/source.tar"
mkdir "$scratch/tree"
tar -xf "$scratch/source.tar" -C "$scratch/tree"

gitleaks dir --no-banner --redact=100 "$scratch/tree"
terraform-docs "$scratch/tree"
diff -u README.md "$scratch/tree/README.md"
if [[ ${1:-} == --repository-only ]]; then
  exit 0
fi

require_version terraform "$(terraform version -json | jq -er .terraform_version)"
require_version opentofu "$(tofu version -json | jq -er .terraform_version)"
require_version tflint "$(tflint --version | awk 'NR == 1 {print $3}')"
require_version trivy "$(trivy --config /dev/null --version | awk 'NR == 1 {print $2}')"

tree=$scratch/tree
cd -- "$tree"
export TF_IN_AUTOMATION=1 TF_PLUGIN_CACHE_DIR="$scratch/providers"
export TF_CLI_CONFIG_FILE="$scratch/terraform.rc"
mkdir "$TF_PLUGIN_CACHE_DIR"
: > "$TF_CLI_CONFIG_FILE"
unset TF_DATA_DIR

terraform fmt -check -recursive -no-color
roots=(. example.d)
failed=0
for root in "${roots[@]}"; do
  flags=(-backend=false -input=false -no-color)
  if [[ $root != . ]]; then
    flags+=(-lockfile=readonly)
  fi
  if terraform -chdir="$root" init "${flags[@]}" && terraform -chdir="$root" validate -no-color; then
    if [[ $root == . ]]; then
      terraform test -no-color || failed=1
    fi
  else
    failed=1
  fi
  tflint --chdir="$root" --config="$tree/.tflint.hcl" --format=compact || failed=1
done

mkdir "$scratch/tofu-tree" "$scratch/tofu-providers"
tar -xf "$scratch/source.tar" -C "$scratch/tofu-tree"
export TF_PLUGIN_CACHE_DIR="$scratch/tofu-providers"
tofu -chdir="$scratch/tofu-tree" fmt -check -recursive -no-color
if tofu -chdir="$scratch/tofu-tree" init -backend=false -input=false -no-color && tofu -chdir="$scratch/tofu-tree" validate -no-color; then
  tofu -chdir="$scratch/tofu-tree" test -no-color || failed=1
else
  failed=1
fi

printf '{}\n' > "$scratch/trivy.yaml"
trivy config --config "$scratch/trivy.yaml" --cache-dir "$scratch/trivy-cache" \
  --misconfig-scanners terraform --skip-check-update --skip-version-check --disable-telemetry \
  --exit-code 1 . || failed=1
exit "$failed"
