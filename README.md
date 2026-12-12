# 🏮 Ship Lantern — proof-of-shipping board for Gno.land builders

> Built for the **Gnome Tavern Hackathon** (DoraHacks × Gno.land).
> Unofficial entry — not affiliated with or endorsed by Gno.land or DoraHacks.

![Ship Lantern leaderboard (local demo mirror)](screenshots/01-leaderboard.png)

## The problem

Hackathons end, but the best teams keep shipping — and retention programs
(including this hackathon's own Builder Retention Prizes) pay for exactly
that. Yet there is no single public place where a builder's shipping
history lives. Updates are scattered across chat, social posts and commit
logs, so judges, grant reviewers and users cannot see at a glance **who is
still active and who went quiet after demo day**.

## The solution

Ship Lantern is a Gno realm that gives every project a lantern:

- **RegisterProject** lights your lantern (one per realm path).
- **LogShip** records every release with a public proof link — owner-only,
  timestamped by block height.
- **Endorse** lets other addresses add glow — one per address, never your own.
- Silence makes the lantern **dim**: the score decays as blocks pass
  without a ship.

### The mechanic: Lantern Score

```
Lantern Score = 10 × ships + 7 × endorsements + freshness bonus
freshness: +20 (last ship ≤10k blocks ago) · +10 (≤50k) · +5 (≤200k) · 0 after
tiers:     Dark 0 · Flickering 1–29 · Lit 30–79 · Bright 80–149 · Beacon 150+
```

The score is computed live in the realm from block height — no oracle, no
off-chain indexer, no admin who can edit the board.

**Honesty by design:** a "ship" is a builder's public claim, not a verified
fact. The realm enforces ownership, uniqueness, anti-self-endorsement and
timestamps; the mandatory proof link lets anyone check the claim. That is
the point of putting the log on-chain instead of in a spreadsheet.

## Architecture

| Piece | What it is |
|---|---|
| `realm/shiplantern/shiplantern.gno` | The whole product: state, rules, scoring, and `Render` pages (leaderboard / `how` / `project/<id>`) served by gnoweb — no frontend needed |
| `realm/shiplantern/shiplantern_test.gno` | 6 tests: registration, validation, owner-only shipping, endorsement rules, freshness decay, leaderboard order + markdown escaping |
| `demo/index.html` | Standalone interactive mirror of the realm rules for judges without a wallet (seed rows are labelled demo data) |
| `demo/ship-lantern-local-demo.mp4` | 12-second local demo recording of the mirror (register → ship → score 30 "Lit") |
| `scripts/deploy-testnet.sh` | Guided Onyx testnet deploy: module-path fix, tests, simulate, addpkg, seed calls |

Caller authentication uses the interrealm-v2 pattern: crossing functions
take `cur realm`, reject spoofed realms (`cur.IsCurrent()`) and non-user
calls (`cur.Previous().IsUserCall()`), and take the owner identity from
`cur.Previous().Address()` — never from a parameter a caller could forge.
User text is escaped before it is echoed into Render markdown.

## Run it

### Tests (Gno v1.8.1)

```sh
# install the toolchain: https://docs.gno.land (gno, gnokey, gnodev)
export GNOROOT="$HOME/.gno/src"   # wherever your gno source checkout lives
cd realm/shiplantern
gno fmt -w ./...
gno lint ./...        # clean
gno test -v ./...     # 6/6 PASS
```

### Local demo (no wallet)

Open `demo/index.html` in any browser. Register a project, log a ship as
its owner, endorse from another demo address, then press
"+60,000 blocks" and watch freshness bonuses decay — the same rules and
formula as the realm.

### Deploy to the Onyx testnet

```sh
gnokey add shiplantern                 # fresh testnet-only key
gnokey list                            # copy your g1... address
# fund it at https://faucet.gno.land (hCaptcha — a human step)
DEPLOYER_ADDR=g1...youraddress... ./scripts/deploy-testnet.sh
```

The script points `gnomod.toml` at `gno.land/r/<your-address>/shiplantern`,
runs the tests, simulates the `addpkg` transaction to measure gas, and
prints the exact deploy + seed commands. A public realm path cannot be
redeployed, so deploy only green code.

Live board after deploy: `https://onyx.testnets.gno.land/r/<your-address>/shiplantern`
— call `RegisterProject` / `LogShip` / `Endorse` from gnoweb's Actions tab
(Adena wallet) or with `gnokey maketx call`.

## Why it fits Gno.land

- **Realms rendering themselves** is Gno.land's signature: the leaderboard,
  project pages and rules page are all `Render` markdown — zero hosting.
- **Retention-native:** the board literally visualises the behaviour the
  retention prizes reward (monthly releases, public updates, community
  endorsements), and stays useful after the hackathon for grants and
  ecosystem discovery.
- **Composable:** `LanternScore(id)` and `Milestone(id)` are plain getters
  other realms can read (e.g. a grants realm gating on "Lit or brighter").

## Roadmap (retention phase)

1. Mainnet deploy + seed with Gnome Tavern finalists who opt in.
2. Category filters and a "recently shipped" feed page in Render.
3. Optional proof checkers: realm-path proofs verified against on-chain
   package existence.
4. Embeddable score badge (Render path returning markdown for READMEs).

## Status

- ✅ Realm built, `gno test` 6/6 PASS, `gno lint` clean (Gno v1.8.1, 12 Dec 2026)
- ✅ Interactive local demo + screenshots + 12s demo video
- ⏳ Onyx testnet deploy — needs a faucet-funded key (human hCaptcha step);
  one-command script ready in `scripts/deploy-testnet.sh`
- ⏳ Demo video of the live testnet board — recorded right after deploy
