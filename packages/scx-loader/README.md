# scx-loader

[scx_loader](https://github.com/sched-ext/scx-loader): a D-Bus daemon that
starts, stops and switches [sched_ext](../scx/) schedulers, with the `scxctl`
CLI. Depends on the [scx](../scx/) package for the schedulers themselves.

The `scx_loader.service` unit ships **disabled**.

## Install

```sh
sudo apt install scx-loader
```

## Configure

Edit `/etc/scx_loader.toml`:

```toml
default_sched = "scx_lavd"
default_mode  = "Auto"     # Auto | Gaming | LowLatency | PowerSave | Server

# per-scheduler flags per mode:
# [scheds.scx_lavd]
# gaming_mode = ["--performance"]
```

`scxctl list` shows the schedulers the loader knows about. A few in-tree
schedulers (`scx_layered`, `scx_mitosis`) are not wired into the loader and
are only available through `scx.service` (see [scx](../scx/)). Use one
mechanism or the other, not both at once.

```sh
sudo systemctl enable --now scx_loader
scxctl get                 # current scheduler + mode
scxctl switch scx_bpfland
scxctl stop
journalctl -u scx_loader -b
```

## Packaging notes

- Built from the upstream release tag `v<version>` with every crate vendored
  (same `fetch.sh` path as [scx](../scx/)). `scx_loader` and `scxctl` moved
  out of the main scx tree in v1.1.x.
- `scxtui` was shipped here up to 1.1.3; upstream dropped it in v1.2.0
  (sched-ext/scx-loader#78) and moved it back to sched-ext/scx as
  `tools/scxtui`, where it drives `scx.service` and no longer talks to
  scx_loader. It now ships in the [scx](../scx/) package together with
  `scxcli` (`Breaks/Replaces: scx-loader (<< 1.2.0)`).
- The upstream default config is installed as the vendor default
  (`/usr/share/scx_loader/config.toml`); `/etc/scx_loader.toml` is a conffile
  for local overrides.
- Version bumps wait for review (`"automerge": false`).
