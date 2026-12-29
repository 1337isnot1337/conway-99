# Native append of the certified triangle zeros

[The original checkpoint 95 run](https://github.com/1337isnot1337/conway-99/actions/runs/44650016002) completed the native build
and the independent protobuf replay. [The acceptance record](https://github.com/1337isnot1337/conway-99/blob/eabe26ab7379f23ddf235c0e281aba55ce5326a2/experiments/logs/root-prism-free/f0-triangle-gap-native-root-acceptance01.json)
lists all 40 files recovered from the run and the checks on their contents.
The run made no optimizer call.

## Accepted mathematical input

The [independent literal replay](../experiments/logs/root-prism-free/f0-recorded-triangle-spectral-gap-literal-root-acceptance01.json)
recomputes all 37,548 principal minors for the complete 5,364 recorded
triangle family. It confirms exactly 3,156 negative determinants, all with
nonnegative proper minors, and checks every triangle origin and both
proposed row families. Worker and elapsed-owner times are 13.516 and
13.725 seconds under 30/45-second limits. All exact terminal texts are
preserved. Root separately checks all failed indices and complete row-key
hashes; root does not claim another matrix-arithmetic replay.

For a failed triangle index t, append the single row
\[
x_{71382+t}=0.
\]
The accepted native indicator is the AND of the same three original
exterior-edge variables. The row therefore forbids that actual triangle.
The corresponding three-edge cover follows from the existing AND lower
row, so it is not duplicated.

## Exact native change

| Quantity | Accepted parent | Verified new model |
| --- | ---: | ---: |
| Variables | 80,730 | 80,730 |
| Constraints | 300,795 | 303,951 |
| Coefficient occurrences | 3,337,296 | 3,340,452 |

All 3,156 rows appear in ascending failed-triangle index. Every existing
variable and constraint remains unchanged. The complete accepted raw
parent, 39,512,348 bytes with SHA256
56f6be31b4714825fb6d546ca79420e0ee0d25da05231a0eea322e514473bed8,
must be the exact prefix of the new serialized model.

The row-key array SHA256 is
68cbeeb785a7d68e7141464bd3c9c9274bebddcd33875ea4c843494f2da44b4c.
Each row retains its triangle index, three vertices, three original edge
IDs, native indicator and complete target/support origin.

The producer checks all 3,156 affected indicator messages, 9,468 edge
variable occurrences and 12,624 complete AND constraint messages. The
independent checker reconstructs each triangle from the native AND rows
before comparing it with the accepted arithmetic record. It then compares
every original message, every appended constraint, the entire suffix,
the complete row ledger and the restoration manifest. Removing the suffix
must recover every original parent byte.

A source review identified an omitted comparison between the transport
receipt's raw identity and the independently inspected model. The final
checker includes that comparison. Its original unrun draft is preserved.
No controls or native run occurred before the correction.

## Bound execution and preservation

The [actual configuration](../experiments/logs/root-prism-free/f0-triangle-gap-native-configuration01.json)
has twelve actual inputs, six source references, ten successful authority
statuses and twenty-five cross-references. Producer, independent checker,
driver, actual configuration and complete workflow have source reviews.

The [root gate](../experiments/logs/root-prism-free/f0-triangle-gap-native-ci-root-gate01.json)
binds thirty-three dependencies. The workflow checks all exact byte
counts and hashes, the expected push parent and branch, and the first
run attempt before compiling the pinned Python sources. Its sparse
checkout contains exactly thirty-six paths.

Controls have 10/15-second worker/owner bounds. Preparation and complete
independent replay each have 120/135-second bounds. The driver has a
420-second acceptance limit; the main CI job has a twelve-minute limit.
All four phase owners must retain terminal records, reap children and
stop their process groups. The gate allows one model preparation, one
complete replay, zero optimizer calls and no automatic retry.

Original small reports, logs, owners, the suffix and the append ledger
are exported losslessly. The complete model archive is retained and
exported in three bounded chunks with per-chunk and whole-archive
identities. Export does not itself accept a model.

## Search and remaining scope

The 39,562,844-byte result has SHA-256
`39214fee13d9afeb44486d610206bec8039c0640064ee657fd5b153b74c93534`.
Its 50,496-byte suffix contains all 3,156 unit constraints in the recorded
order. Removing that suffix recovers the accepted parent byte for byte.

Neither the incidence-model query nor a query against this model ran.
The archived query sources supply no authorization. A query would require
its own configuration, preflight and production gate.

This model concerns the fixed F0 globally prism-free/F-free 18+18 shell
and exactly the recorded triangle family. General exterior pair caps,
a compatible second-component completion and the other component cases
remain unresolved. No graph or component exclusion follows from this
append.
