#!/usr/bin/env bash
# Local review only. No RPC, wallet, signing or publishing commands.
set -euo pipefail
cd "$(dirname "$0")"
case "${1:-}" in
  ""|--checksums) ;;
  *) echo "Usage: bash review.sh [--checksums]" >&2; exit 2 ;;
esac
if command -v sha256sum >/dev/null; then
  sum=(sha256sum)
else
  sum=(shasum -a 256)
fi

"${sum[@]}" -c - <<'HASHES'
e19abbb60e44df20e8b1807e0cd3ed495d66cc9b0df53d8bce3154cea6889213  onyx/ggg_names_v1/gnomod.toml
dd15b29cb8690cf288d96f6ca6b50e13f5e6d42d19c39bfd06472e105d2f5f60  onyx/ggg_names_v1/names.gno
e19abbb60e44df20e8b1807e0cd3ed495d66cc9b0df53d8bce3154cea6889213  mainnet/ggg_names_v1/gnomod.toml
dccd0cea8d6ccd842cf29808a018b35e2a596befad630a748eea66be7a853340  mainnet/ggg_names_v1/names.gno
ef7e263fec0ef3898cac633b5567ef884647fe8ff02ac729484639d727f678e1  history/onyx/ggg_names_v1/gnomod.toml
c1c2db9c3a45e1f0bba7cfbb145b5d8c9b99500ff80ebf2a8da9deee74baa9b6  history/onyx/ggg_names_v1/names.gno
HASHES

# Compare the entire shared implementation between the header and version label.
logic() { sed '1d; /^func RegistryVersion()/,$d' "$1"; }
cmp <(logic onyx/ggg_names_v1/names.gno) <(logic mainnet/ggg_names_v1/names.gno)
cmp onyx/ggg_names_v1/gnomod.toml mainnet/ggg_names_v1/gnomod.toml
cmp <(logic onyx/ggg_names_v1/names.gno) <(logic history/onyx/ggg_names_v1/names.gno)
grep -Fq 'GGG_NAMES_ONYX_V1:100000000ugnot:' onyx/ggg_names_v1/names.gno
echo "Canonical paths and registry logic checked."
if [[ ${1:-} == --checksums ]]; then exit 0; fi

command -v gno >/dev/null || { echo "Install the gno CLI to run the VM tests." >&2; exit 1; }
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
base=onyx/ggg_names_v1
module() { sed -n 's/^module = "\(.*\)"$/\1/p' "$1/gnomod.toml"; }
from=$(module "$base")
for network in onyx mainnet; do
  src=$network/ggg_names_v1
  to=$(module "$src")
  [[ -n $from && -n $to ]]
  dir=$scratch/$src
  mkdir -p "$dir"
  cp "$src/gnomod.toml" "$src/names.gno" "$dir/"
  # Point the mock bank at the correct package address for each snapshot.
  sed "s|$from|$to|g" "$base/names_test.gno" > "$dir/names_test.gno"
  cat > "$dir/demo_test.gno" <<'GNO'
package ggg_names_v1

import (
    "chain"
    "testing"
)

func TestPlayerJourney(cur realm, t *testing.T) {
    reset()
    testing.SetRealm(testing.NewUserRealm(alice))
    Register(cross(cur), "Aurora_7")
    if Owner("aurora_7") != string(alice) { t.Fatal("owner") }
    println("1. First claim", Lookup(string(alice)))

    testing.SetRealm(testing.NewUserRealm(bob))
    rejects(t, func() { Register(cross(cur), "AURORA_7") })
    if Owner("Aurora_7") != string(alice) { t.Fatal("collision") }
    println("2. Second wallet rejected for AURORA_7")

    testing.SetRealm(testing.NewUserRealm(alice))
    coins := chain.NewCoins(chain.Coin{Denom:"ugnot", Amount:renamePrice})
    testing.SetOriginSend(coins)
    testing.IssueCoins(chain.PackageAddress("MODULE_PATH"), coins)
    Rename(cross(cur), "Aurora_7", 1, "Nova_7")
    if Owner("Nova_7") != string(alice) || profiles[alice].revision != 2 { t.Fatal("rename") }
    println("3. Paid rename in the local VM", Lookup(string(alice)))
    if Available("Aurora_7") || Owner("Aurora_7") != "" { t.Fatal("retirement") }
    if len(profiles[alice].history) != 2 { t.Fatal("history") }
    println("4. Aurora_7 is retired. History", History(string(alice)))
}
GNO
  sed "s|MODULE_PATH|$to|g" "$dir/demo_test.gno" > "$dir/journey_test.gno"
  rm "$dir/demo_test.gno"
  echo "Testing $to in a fresh local VM"
  args=()
  if [[ -n ${GNOROOT:-} ]]; then args+=(-root-dir "$GNOROOT"); fi
  (cd "$dir" && gno test -v "${args[@]}" .)
done
