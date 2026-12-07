# elixir-hex-otp26-erlang-range-pin

**SCA-5567 probe** - copy of `elixir-hex-latest-otp26` whose `.whitesource` pins `versioning.erlang` to `>=26 <28` instead of the 4-part `26.2.5.20`. Covers the range format of the erlang versioning requirement (SCA-5567: Mend's semver parser vs containerbase's 4-part erlang versions).

---

# elixir-hex-latest-otp26

**SCA-4876 Wave 3, Probe #6 — Flagship probe**

## Feature exercised

Two orthogonal Hex/Elixir detection properties exercised by a single minimal project:

1. **Hex 2.x 6-tuple lockfile shape** — every entry in `mix.lock` is an 8-field 6-tuple
   `{:hex, :name, "version", "inner_sha", [managers], [dep_list], "hexpm", "outer_sha"}`.
   Hex 1.x emitted 4-tuples (no `outer_checksum`). Mend must parse both shapes; this probe
   pins the 6-tuple shape so a regression that drops `outer_checksum` parsing surfaces here.

2. **Phoenix `optional: true` on `:jason` — OTP 26 stdlib `:json` path** — OTP 26 ships
   `:json` in the standard library. Phoenix 1.7+ declares `:jason` as `optional: true`.
   When no package in the dependency tree explicitly requests `:jason`, Mix resolves it as
   inactive and it is NOT written to `mix.lock`. Mend must NOT report jason as a transitive
   dependency of phoenix in this configuration.

## OTP-26 stdlib :json hypothesis — CONFIRMED

`jason` does NOT appear in `mix.lock`.

Resolution log (Elixir 1.19.5 / OTP 28, lockfile shape identical to 1.16/OTP 26):

```
Resolving Hex dependencies...
New:
  mime 2.0.7
  phoenix 1.8.7
  phoenix_pubsub 2.2.0
  phoenix_template 1.0.4
  plug 1.19.2
  plug_crypto 2.1.1
  telemetry 1.4.2
  websock 0.5.3
  websock_adapter 0.5.9
```

`jason` is absent because phoenix 1.8.7 declares it as `optional: true` and no
other dependency in this graph has a hard requirement on it. Mix only activates
optional deps when another package in the graph demands them. Since this project
deliberately omits an explicit `{:jason, ...}` entry, the optional activation
never fires.

`lib/probe.ex` uses `:json.encode/1` (OTP 26+ stdlib) directly, confirming that
the application does not need the jason hex package on OTP 26+.

## Lockfile shape — 6-tuple confirmed

Every entry in `mix.lock` is a Hex 2.x 6-tuple (8 fields):

```elixir
"mime": {:hex, :mime, "2.0.7", "b8d7...", [:mix], [], "hexpm", "6171..."}
#                     ^ver     ^inner_sha  ^mgrs ^deps ^repo   ^outer_sha
```

Fields 7 and 8 (`"hexpm"` repository name and `outer_checksum`) are the additions
introduced in Hex 2.x. All 9 entries in this lockfile use the 6-tuple form.

## Expected dependency tree

Direct dependencies (2):
- `phoenix` 1.8.7 — hex.pm, `:prod`
- `plug` 1.19.2 — hex.pm, `:prod`

Transitive dependencies (7):
- `mime` 2.0.7 — via plug + phoenix_template
- `phoenix_pubsub` 2.2.0 — via phoenix (non-optional)
- `phoenix_template` 1.0.4 — via phoenix (non-optional)
- `plug_crypto` 2.1.1 — via plug + phoenix
- `telemetry` 1.4.2 — via plug + phoenix
- `websock` 0.5.3 — via websock_adapter
- `websock_adapter` 0.5.9 — via phoenix (non-optional in 1.8.x)

Explicitly absent (Mend regression target):
- `jason` — must NOT appear; phoenix declares it `optional: true` and no other
  dep in this graph has a hard requirement. If Mend reports jason as a transitive,
  it is either (a) ignoring the `optional: true` flag in the lockfile dep list, or
  (b) misreading phoenix's manifest deps from hex.pm metadata rather than the
  resolved lockfile.

## Mend config

**Bucket A — default-emit**, `elixir, erlang` pinned in `.whitesource`:

```json
{
  "scanSettings": {
    "versioning": {
      "elixir": ">=1.16 <2",
      "erlang": ">=26 <28"
    }
  }
}
```

Both keys pinned because Elixir versions are tied to specific OTP versions — the
optional-activation behavior of `:jason` is OTP-version-sensitive (OTP 26 ships
`:json`; earlier releases do not). Leaving OTP free to drift could change the
transitive set and invalidate the assertion.

No additional dimensions (no `whitesource.config`, no branch/project-token scoping,
no suppression rules).

## Toolchain

The lockfile was generated with Elixir 1.19.5 / OTP 28 (locally available). The
lockfile 6-tuple format is identical between OTP 26 and OTP 28 — Hex 2.x has used
this format since Hex 2.0. `.tool-versions` pins `elixir 1.16.2-otp-26` /
`erlang 26.2.5` to direct Mend's `install-tool` resolver to the target OTP 26
runtime, matching the probe's semantic intent. The lockfile itself is stable across
that version range.
