# Player Identity Registry

**A player can change names without giving away yesterday’s win.** Games can keep the verified wallet with each score and still show the original name. Try to take Alice’s retired name as Bob.

[Interactive replay](https://aloislien-setc.github.io/player-identity-registry/) · [Watch 52 seconds](https://aloislien-setc.github.io/player-identity-registry/watch.html) · [Onyx realm](https://onyx.testnets.gno.land/r/g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t/ggg_names_v1) · [Mainnet · live](https://gno.land/r/g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t/ggg_names_v1) · [Built on Gno.land](https://gno.land/)

No wallet, account or installation needed. Try your own spelling at step three. Recheck the public nodes in **Network**. For offline replay, download [index.html](docs/index.html).

| What you see | Where it runs | What it proves |
|---|---|---|
| Replay | Scripted illustration in your browser | How the policy works for Alice and Bob |
| Network | Live read-only requests to the selected public node | Reported chain, package status and, when live, version |
| `bash review.sh` | Actual Gno VM, local test balances | Ownership, retirement, stale updates and payment invariants on both source snapshots |
| Deployment receipts below | Historical chain records | Package submission only |

[Integrate a scoreboard](INTEGRATION.md). None of these steps sends a transaction. The original game uses PostgreSQL for player names today.

[![Registry verification](https://github.com/AloisLIEN-SetC/player-identity-registry/actions/workflows/verify.yml/badge.svg)](https://github.com/AloisLIEN-SetC/player-identity-registry/actions/workflows/verify.yml)

**Who owns a player name after a rename?** A Gno realm binds one public pseudonym to a wallet address. When a player changes their name, the previous spelling and all its case variants stay unavailable. A second wallet cannot claim the old identity.

[Inspect the Onyx source](onyx/ggg_names_v1/names.gno) · [Read the tests](onyx/ggg_names_v1/names_test.gno) · [Check the mainnet package](mainnet/ggg_names_v1) · [Run the walkthrough](review.sh)

![Replay of the local VM test. Alice claims Aurora_7, Bob is refused, Alice renames to Nova_7 and the old name stays retired.](journey.svg)

*24-second visual replay of [TestPlayerJourney](https://github.com/AloisLIEN-SetC/player-identity-registry/actions/runs/49130056419/job/151130804407) on 13 December 2026. The four steps below also work as a text transcript.*

## Try it without a wallet

The walkthrough runs the actual realm in two fresh local Gno VMs. It requires Bash and the [Gno CLI](https://docs.gno.land/). No RPC endpoint, account, database or live funds are required. The same walkthrough runs in [GitHub Actions](https://github.com/AloisLIEN-SetC/player-identity-registry/actions/workflows/verify.yml).

```sh
git clone -c core.autocrlf=false https://github.com/AloisLIEN-SetC/player-identity-registry.git
cd player-identity-registry
bash review.sh --checksums
bash review.sh
```

The checksum-only command checks six file hashes and compares both implementations. The full script runs eleven regression tests and the player journey on each snapshot. The [workflow](.github/workflows/verify.yml) pins the Gno toolchain. The runner adapts the mock bank address to each module in a temporary directory, leaving all published files unchanged.

| Step | Player action | What you can verify |
| --- | --- | --- |
| 1 | Alice claims `Aurora_7` | `Lookup` returns the display name and revision 1. |
| 2 | Bob tries `AURORA_7` | The claim fails. Alice still owns the name. |
| 3 | Alice renames to `Nova_7` | Alice holds the new name at revision 2. A separate test checks the beneficiary balance. |
| 4 | Look up `Aurora_7` again | It has no active owner, yet remains unavailable. Alice's history contains both entries. |

## What's on the network?

**Both networks are live.** Onyx passed GPAS and activated at block 1,873,181 on 15 December 2026. On mainnet, [GPAS passed](https://gpas.gno.land/?path=gno.land%2Fr%2Fg1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t%2Fggg_names_v1) and [activation succeeded at block 2,292,422](https://rpc.gno.land/tx?hash=0xD670B9D55895C67740CC4B87FF2DA066941C818C806C212F4F4EA56BCFD9B4C6) on 15 December 2026. RegistryVersion and the rendered page responded on gnoland-1. Verify both networks with the **Network** tab. The video predates activation.

Mainnet realm · `gno.land/r/g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t/ggg_names_v1`

| Network | Package and deployment record | Source |
| --- | --- | --- |
| Onyx · `onyx-1` | [GnoWeb](https://onyx.testnets.gno.land/r/g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t/ggg_names_v1) · [GPAS](https://gpas.onyx.testnets.gno.land/?path=gno.land%2Fr%2Fg1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t%2Fggg_names_v1) · [submission 1,873,170](https://rpc.onyx.testnets.gno.land/tx?hash=0x33F6AD8A1710AC161D419036D9CB34553B759A0256EF9DD54ACA595702E34571) · [activation 1,873,181](https://rpc.onyx.testnets.gno.land/tx?hash=0xB2DDAA8F20984E704B55B4B1E46F36D85591A6CFE6A9F2A26B02021D3A6E76BD) | [Onyx package](onyx/ggg_names_v1) |
| Historical Onyx · `onyx-1` | [GnoWeb](https://onyx.testnets.gno.land/r/g1egtnurppfnh7exvzpwu3nrfyw57lmf4d375rl4/ggg_names_v1) · [block 735122](https://rpc.onyx.testnets.gno.land/tx?hash=0x23B0CD3120F8BEFD37F18406930D12DBCF17862B835137429A9C42BD5221667E) | [Onyx package](history/onyx/ggg_names_v1) |
| Mainnet · `gnoland-1` | [GnoWeb](https://gno.land/r/g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t/ggg_names_v1) · [block 1425955](https://rpc.gno.land/tx?hash=0x857F971737169751CB7088F1B52F482902DAEA864B56542866CDAF72F776E95B) | [Mainnet package](mainnet/ggg_names_v1) |

Both current deployments share the same package path and publisher. Each chain keeps its own records. The original Onyx deployment used a different publisher. Its sources are archived unchanged from [commit ff0c27c](https://github.com/AloisLIEN-SetC/player-identity-registry/tree/ff0c27c5694588218b8ce47bee9a25e8cba7396d/onyx/ggg_names_v1). No existing records or balances migrate. The film shows the original deployment. Each folder preserves its own `gnomod.toml` and `names.gno` with LF line endings. The source differences are the header, version marker and GnoWeb description. The registry logic is identical. Hashes in [review.sh](review.sh) check local files against recorded digests. They do not query or attest to current chain state.

## Contract guide

- **Write** — `Register` accepts a direct user call with no attached payment. `Rename` requires the current display name, current revision, an available new name and exactly **100 GNOT** (100,000,000 ugnot). Network and storage charges are separate. The beneficiary is fixed in the source.
- **Read** — `Owner` resolves a current name to an address. Use `Available` to distinguish a free name from a retired name. `Lookup` and `History` return JSON strings for an address. `RegistryVersion` identifies the package version, fee and beneficiary.
- **Names** — 3–16 ASCII letters, digits or underscores. The index is case insensitive. Reserved names and variants such as `admin_42` are rejected. Only the owner can rename, using the exact current spelling and revision.
- **Privacy** — Name history is public and permanent. Use a pseudonym you are comfortable linking to a public address. One address can hold one current name. A person can control several addresses.

## Scope and attribution

This repository contains the complete standalone registry. GnoGno Go! is the game that motivated it. The game client, server, progression and commercial purchases are separate. The game keeps its own PostgreSQL identity records independently of the standalone registry. The realm awards no lives, scores or speed upgrades.

Personal project independent of Graiphic. No official affiliation with Gno.land. [Built on Gno.land](https://gno.land/) · [Attribution, network license and scope](ATTRIBUTION.md).
