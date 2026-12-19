#!/usr/bin/env bash
set -euo pipefail

cd -- "$(git rev-parse --show-toplevel)"
engine=$(command -v terraform)
expected=$(awk '$1 == "terraform" { print $2 }' .tool-versions)
[[ $("$engine" version -json | jq -er .terraform_version) == "$expected" ]]
image=floci/floci-az@sha256:8e1a114d6c322691e48880dfb8f52b42b62808d86366b962621f948b0aa637f3 # 0.20.0
scratch=$(mktemp -d)
container=
cleanup() {
  if [[ -n "$container" ]]; then
    docker rm -f "$container" >/dev/null 2>&1 || true
  fi
  rm -rf -- "$scratch"
}
trap cleanup EXIT

mkdir -p "$scratch/tree" "$scratch/home"
git ls-files --deduplicate -z | tar --no-recursion --null -T - -cf "$scratch/source.tar"
tar -xf "$scratch/source.tar" -C "$scratch/tree"
cp tests/emulator/provider.tf "$scratch/tree/example.d/emulator_override.tf"
cp tests/emulator/variables.tf "$scratch/tree/example.d/emulator_variables.tf"
container=$(docker run --rm -d -p 127.0.0.1::4577 \
  -e FLOCI_AZ_TLS_ENABLED=true \
  -e FLOCI_AZ_SERVICES_FUNCTIONS_ENABLED=false "$image")
port=$(docker port "$container" 4577/tcp)
[[ "$port" =~ ^127\.0\.0\.1:[0-9]+$ ]]
host="localhost:${port##*:}"
base="https://$host"

# Wait for both the certificate and HTTPS metadata, then verify every cloud endpoint.
for attempt in {1..60}; do
  if curl --noproxy '*' -fsS "http://$host/_floci/tls-cert" -o "$scratch/ca.pem" 2>/dev/null &&
    curl --noproxy '*' --cacert "$scratch/ca.pem" -fsS \
      "$base/metadata/endpoints?api-version=2022-09-01" -o "$scratch/metadata.json" 2>/dev/null; then
    break
  fi
  sleep 1
done
jq -e --arg base "$base" '
  .resourceManager == $base and .authentication.loginEndpoint == ($base + "/") and
  .microsoftGraphResourceId == ($base + "/")
' "$scratch/metadata.json" >/dev/null

cd -- "$scratch/tree/example.d"
owner=example-team
run() {
  env -i PATH="$(dirname "$engine"):/usr/bin:/bin" HOME="$scratch/home" \
    TF_IN_AUTOMATION=1 TF_INPUT=0 SSL_CERT_FILE="$scratch/ca.pem" \
    TF_VAR_emulator_metadata_host="$host" \
    TF_VAR_subscription_id=00000000-0000-0000-0000-000000000001 \
    TF_VAR_owner="$owner" "$engine" "$@"
}

# Provider installation needs the system CA; emulator API calls use temporary trust.
env -i PATH="$(dirname "$engine"):/usr/bin:/bin" HOME="$scratch/home" \
  TF_IN_AUTOMATION=1 TF_INPUT=0 "$engine" init -backend=false -lockfile=readonly -no-color
run apply -auto-approve -no-color
run plan -detailed-exitcode -no-color

owner=updated-example-team
run apply -auto-approve -no-color
run show -json | jq -e --arg owner "$owner" '
  [.values.root_module.child_modules[].resources[] |
    select(.type == "azurerm_resource_group") | .values.tags.owner] == [$owner]
' >/dev/null
run plan -detailed-exitcode -no-color
run destroy -auto-approve -no-color
[[ -z $(run state list) ]]

# AzureAD 3.10 queries the Graph beta API, which Floci 0.20.0 does not implement.
# Mock group discovery while using the real AzureRM role-assignment API.
mkdir -p tests
cp "$scratch/tree/tests/emulator/rbac.tftest.fixture" tests/rbac.tftest.hcl
run test -test-directory=tests -no-color
