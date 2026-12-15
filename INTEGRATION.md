# Add a scoreboard without trusting a display name

Mainnet · [gno.land/r/g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t/ggg_names_v1](https://gno.land/r/g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t/ggg_names_v1) is live on gnoland-1. The [canonical Onyx deployment](https://onyx.testnets.gno.land/r/g1kw3pcg8std2w989me6akdj3lkv7m8fhefldc0t/ggg_names_v1) uses the same path on onyx-1. Read each chain independently. Pin the chain ID and path together. Verify the publisher from package metadata and the rename beneficiary from RegistryVersion separately. GnoGno Go! still uses PostgreSQL for player names. The example below illustrates how another game could integrate this realm.

1. Pin a chain and package path from the README. Check the node chain ID, metadata and RegistryVersion. Never substitute another chain. For consistent reads, use a single verified height where available. A public node can fail or provide stale data.
2. Authenticate the player separately. Store each score with the network, realm, verified address, display name, revision and block height. Never grant access based on a display name.
3. For a profile, query Lookup(address) and decode the JSON string. Preserve the old label on old scores. Show the current label beside it only for the same address.
4. For a search, Owner returns a string. If it is empty, check Available too. A retired name has no owner and is unavailable. Invalid names may raise an error. Show an unknown state on failed reads.
5. The first claim takes a direct wallet call to Register with no coins attached. Network costs may apply. Rename requires the exact previous spelling, current revision and next name, with 100 GNOT plus separate network costs. A concurrent change can invalidate the request. Refresh, compare and request fresh consent. Never automatically repeat an uncertain transaction.

## Example read expressions

    Owner("Aurora_7")
    Available("Aurora_7")
    Lookup("<verified g1 address>")
    History("<verified g1 address>")

These are examples, not claims about specific live names. The Network panel shows a working browser implementation of the read protocol. Alice’s two revisions are simulated. TestOldScoreAfterRename independently checks the mixed-case retry and an obsolete revision with the real VM. To reproduce, follow the README and run bash review.sh. Neither this document nor the page needs a private key.

Names are 3–16 ASCII letters, digits or underscores, with reserved names and prefixes. Lowercasing does not prevent lookalikes. Permanent retirement consumes namespace and public history cannot be made private. One person may have many addresses. This component grants no game privileges.

[Built on Gno.land](https://gno.land/) · Keep visible attribution in your application and review the [terms and scope](ATTRIBUTION.md).
