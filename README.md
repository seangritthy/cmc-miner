# CMC ARM Miner

One-command installer for mining **CMC (CMONEY)** with **VerusHash 2.2** on
ARM64 devices — Android/Termux phones, Raspberry Pi, and ARM Linux boxes.

CMC is a Proof-of-Work VerusCoin fork. Pool mining works on any ARM64 device;
solo mining needs a full node (see below).

## Quick start

### Android / Termux

```sh
curl -fsSL https://cmoneycoin.com/static/miner/install.sh | sh
```

Or install from this GitHub repository:

```sh
curl -fsSL https://raw.githubusercontent.com/seangritthy/cmc-miner/main/install.sh | sh
```

Then start mining with **your own** CMC `R...` address:

```sh
primo-arm-miner -a verus \
  -o stratum+tcp://pool.cmoneycoin.com:3333 \
  -u YOUR_CMC_ADDRESS.phone -p x
```

Create a CMC address (24-word, self-custody): register at
<https://cmoneycoin.com/register>, then open **Wallet** and follow the 24-word
setup. The mnemonic and WIF never leave your device.

### Linux ARM64 (Raspberry Pi 4/5, Ubuntu, Debian, proot)

```sh
curl -fsSL https://cmoneycoin.com/static/miner/install.sh -o install.sh
sh install.sh
```

Or from GitHub:

```sh
curl -fsSL https://raw.githubusercontent.com/seangritthy/cmc-miner/main/install.sh -o install.sh
sh install.sh
```

### Android APK

Prebuilt app (no Termux needed):

```sh
curl -fsSLO https://raw.githubusercontent.com/seangritthy/cmc-miner/main/bin/primo-arm-miner-1.1.1.apk
```

Or download it from <https://cmoneycoin.com/static/miner/primo-arm-miner-1.1.1.apk> or from this repository: <https://github.com/seangritthy/cmc-miner/blob/main/bin/primo-arm-miner-1.1.1.apk>

## Download source

By default `install.sh` downloads the prebuilt binaries from this GitHub
repository (`raw.githubusercontent.com/seangritthy/cmc-miner/main/bin`).
The base URL is overridable for forks or mirrors:

```sh
CMC_MINER_BASE_URL=https://raw.githubusercontent.com/<you>/cmc-miner/main/bin \
  sh install.sh
```

The installer verifies the SHA-256 of every download against
`bin/SHA256SUMS` before extracting.

## What the installer does

1. Detects ARM64 (refuses other architectures).
2. Downloads the matching build and `SHA256SUMS`.
3. Verifies SHA-256.
4. Installs to `~/.cmc-miner` (Termux: `~/.cmc-miner`) and adds a
   `primo-arm-miner` wrapper on your `PATH`
   (Linux: `~/.local/bin`, Termux: `$PREFIX/bin`).

No root required.

## Solo mining (full node)

Pool mining is the easy path. To mine CMC solo you need a synced CMC node:

```sh
# on a machine that can reach the CMC network
verusd -daemon
verus setgenerate true 4
verus setminingaddress YOUR_CMC_ADDRESS
```

Full node, ports and seed details: <https://cmoneycoin.com/mine>

## Pool details

| Item | Value |
| --- | --- |
| Pool | `stratum+tcp://pool.cmoneycoin.com:3333` |
| Algorithm | `verus` (VerusHash 2.2) |
| Login | `R...address.worker` |
| Password | anything (`x`) |
| Min payout | 1 CMC |
| Fee | 1% |

Payouts are native CMC to the `R...` address in your login. Keep the address
private; anyone with its WIF can spend it.

## Verify the download

```sh
sha256sum -c bin/SHA256SUMS
```

## Files

| Path | Purpose |
| --- | --- |
| `install.sh` | One-command installer (Termux + Linux) |
| `start-mining.sh` | Small wrapper that checks your `R...` address |
| `config.example.json` | Example miner config |
| `bin/` | Prebuilt ARM64 miner (Linux + APK) and `SHA256SUMS` |
| `LICENSE`, `NOTICE`, `PROVENANCE.md` | Upstream licence, attribution and provenance for the miner binary |

## Credits and licence

The miner binary is **Primo ARM Miner v1.1.1** by
[PrimoLab](https://primolab.dev), distributed under
**GPL-3.0-or-later with additional terms**. See `LICENSE`, `NOTICE` and
`PROVENANCE.md`. This repository only packages it with CMC install scripts.

Primo ARM Miner includes a small dev fee (2% on Verus). That fee is part of
the upstream miner, not of CMC.
