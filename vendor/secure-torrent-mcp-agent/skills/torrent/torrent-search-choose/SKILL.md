---
name: torrent-search-choose
description: Present torrent search hits as a numbered table and wait for an explicit user pick before any add-torrent call. Use whenever search returns more than one plausible result or the single hit is not an official authorized artifact.
metadata:
  family: torrent
  version: "1.0"
---

# Present options, then wait

Do not call add-torrent tools until this skill is satisfied.

## When a single hit may be taken without asking

Only if all of the following hold:

- Exactly one result after filtering junk.
- Name, size, and source match the user's request (for example an official distro ISO name plus announced size).
- The user already confirmed they are authorized to fetch that artifact.

Otherwise ask.

## Table

Show at most 8 rows. Sort by seeders descending, then by name match. Drop 0-seed results unless the user asked for a rare item.

Columns:

| # | name | size | seeders | leechers | source | notes |

- `source` is the search plugin or index (qBit plugin name, 1337x, official tracker, etc.).
- `notes` is short — "official ISO", "no magnet", "low seeds".
- Truncate names; keep enough to distinguish builds (arch, version, edition).

After the table, ask one question — which number, or none.

## Filters to apply before showing

- Drop obvious malware-bundle names when the user asked for an OS ISO or signed package.
- Drop results with no magnet and no http(s) .torrent URL unless the client can fetch by infohash.
- Prefer official / project trackers over random indexes when both exist.

## After the pick

Pass to the client skill only:

- chosen row number and name
- magnet or .torrent URL
- requested save path
- infohash if already known

If the user says none, return `status: declined` and stop. Do not pick "the best one".

## Clarifying questions

If every hit looks wrong, ask to refine the query (version, arch, edition) instead of adding anything.
