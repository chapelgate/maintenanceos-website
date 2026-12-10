# Council Disaster Recovery Runbook
# Dell AND Mac both down scenario (CEO relaying Andy voice b0ce6b24 13:04)

## 1. Council Queue While Hosts Are Down
- When Dell host is down: council queue continues on Mac lane only. Builds proceed unaffected; merge waits for Dell to return.
- When Mac host is down: council queue continues on Dell lane only. Builds proceed unaffected; merge waits for Mac to return.
- **Both down**: Council queue is **paused**. No new council verdicts are emitted. The queue holds pending verdicts in memory and flushes them to disk via the on-disk queue file.
- **Default is never GO**: A council cannot GO when its host is down. The build merge likewise waits. Builds carry on independently — they are never blocked by a down council.

## 2. Persisting Pending Verdicts and OUTCOME.json
- **On-disk queue file**: `/home/andy/chapelgate/jobs-work-dell/readiness/.cycle-semaphore.lock` or equivalent queue persistence file. All in-flight verdicts are serialized to this file before the host goes down.
- **In-flight state**: Any council currently deliberating has its state (prompt, model, raw response) snapshotted to `out/raw/` with a timestamped log (`cycle-<pid>-<timestamp>.log`).
- **OUTCOME.json**: Written at merge time from the persisted queue + replayed verdicts. If both hosts are down, OUTCOME.json is **not** written until at least one host recovers and the queue is replayed.

## 3. Restart Order Once a Host Is Back
1. **Timers**: Wait for the `router-diff` timer and any pending nightly diffs to complete. This ensures config consistency before resuming.
2. **Council Queue**: Flush the on-disk queue back into the active council cycle. Resume council verdicts from where they left off.
3. **Replay of In-Flight Verdicts**: Replay any verdicts that were in flight when the host went down. These are read from the on-disk queue and re-submitted through the council pipeline. Any verdict that was `ACCEPTED` or `REJECTED` before the outage retains its status; undecided verdicts are re-evaluated.

## 4. HOLD-RETRY Councils
- Councils that were **HOLD-RETRY** before the outage remain in HOLD-RETRY until the host recovers and the queue is replayed.
- No council is promoted to GO status while its host is down.
- The `council-fast` lane is **untouched** by the outage — it retains its 4 reserved slots above build cap and is never a bottleneck.

## 5. Build Behavior During Outage
- Builds are **never blocked** by a down council. They carry on and the merge waits for the council to recover.
- If both Dell and Mac are down, all builds proceed independently; the final merge is blocked until at least one host recovers and council verdicts are replayed.

## 6. Recovery Procedure (manual)
1. Confirm at least one host (Dell or Mac) is back online.
2. Run `council-restart.sh` (idempotent, safe to run twice — see below).
3. Verify the on-disk queue file is readable and verdicts are replayed.
4. Check `out/OUTCOME.json` has been written with the correct result.
5. Resume normal council operations.

## 7. What Must NOT Be Touched
- The omniroute container
- Golden line 165.227.227.9
- The frozen voice line
- `readiness/security/`
- `QUOTES-INVOICES-OWNER` files
- 64.227.40.86
- 138.68.183.183

## 8. Backup Protocol
- Back up anything edited as `.bak-dr-councils-<timestamp>`.
- Add a `SIGNOFF-TRAIL` row for every change.
- **Delete nothing**.

## 9. Extra Host / Spend
- Any extra host or spend goes in `readiness/PARKED.md` as "council DR host, for Andy".
- Nothing gets bought without explicit approval.