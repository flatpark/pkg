#!/usr/bin/env bash
# scx: sched_ext schedulers from the sched-ext/scx release tag.
set -euo pipefail
. "$(dirname "$0")/../../scripts/lib.sh"
VERSION="$1" WORK="$2"
"$ROOT/scripts/cargo/fetch-tag.sh" scx https://github.com/sched-ext/scx "$VERSION" "$WORK"

# Install manifest: every scheduler that exists in this release, so new or
# removed schedulers need no packaging edit.
TREE="$WORK/scx-$VERSION"
{
    echo 'services/scx etc/default/'
    # scxcli/scxtui: the scx.service front end (moved here from scx-loader
    # in scx-loader 1.2.0). scxcli is the only writer of /etc/default/scx;
    # the polkit policy pins /usr/bin/scxcli, the catalog lists the
    # recommended schedulers.
    echo 'target/release/scxcli usr/bin/'
    echo 'target/release/scxtui usr/bin/'
    echo 'services/catalog.json usr/share/scx/'
    echo 'tools/scxcli/org.sched_ext.scxcli.policy usr/share/polkit-1/actions/'
    ls -d "$TREE"/scheds/rust/scx_* | sed 's|.*/\(scx_.*\)$|target/release/\1 usr/sbin/|'
} > "$TREE/debian/install"
