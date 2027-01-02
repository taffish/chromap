# Chromap

Chromap aligns chromatin profiling reads and reports fragment intervals or read alignments.

Chromap is developed by the [Chromap project](https://haowenz.github.io/chromap/). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `chromap` · `0.3.3-r1`

📖 **Usage guide** — See how to install and use this version on [TAFFISH Hub](https://taffish.github.io/en/apps/chromap/0.3.3-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/chromap) and [GHCR](https://github.com/taffish/chromap/pkgs/container/chromap).

**[Installation](#installation) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

Chromap 0.3.3 provides `chromap` for reference indexing and read alignment on Linux amd64. Merging BED or TagAlign output can need about 10 GiB of additional memory even in low-memory mode. Use fresh output paths because failures can truncate existing files.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`.

```sh
taf update
taf install chromap 0.3.3-r1
```

## Quick Start

Place the reference FASTA `ref.fa` in the working directory and choose an unused `ref.index` path.

```sh
taf-chromap-v0.3.3-r1 -i -r ref.fa -o ref.index
```

Check that Chromap wrote `ref.index` in that directory. This index belongs with the same `ref.fa` used to build it.

## Usage

Work in a fresh, writable directory with `ref.fa`, `read1.fq` and, for
paired reads, `read2.fq`. Use distinct output names. Check that both files
in a pair have the same number of reads. Use matching barcode counts.
The first two calls show wrapper information. The next two address Chromap.

```sh
taf-chromap --help
taf-chromap --version
taf-chromap -- --help
taf-chromap chromap -v
```

Build the index, then map against the same reference. Choose `-k`, `-w`
or `--min-frag-length` at index creation. Rebuild under another name to
change them. Chromap 0.3.3 has no `-H` indexing switch.

```sh
taf-chromap -i -r ref.fa -o ref.index
taf-chromap -x ref.index -r ref.fa -1 read1.fq -o single.bed
taf-chromap -x ref.index -r ref.fa -1 read1.fq -2 read2.fq --BED --summary full.csv -o full.bed
taf-chromap -x ref.index -r ref.fa -1 read1.fq -2 read2.fq --SAM -o aln.sam
```

For gzip input use the corresponding `.gz` files. The following commands
write SAM for the first two presets and pairs for Hi-C.

```sh
taf-chromap --preset atac -x ref.index -r ref.fa -1 read1.fq.gz -2 read2.fq.gz --SAM -o atac.sam
taf-chromap --preset chip -x ref.index -r ref.fa -1 read1.fq.gz -2 read2.fq.gz --SAM -o chip.sam
taf-chromap --preset hic -x ref.index -r ref.fa -1 read1.fq.gz -2 read2.fq.gz -o hic.pairs
```

### Command mode and paths

Options go to `chromap` by default. A command name first selects an executable
inside the image. Use `taf-chromap chromap -h` or `taf-chromap -- --help`
for native help. `taf-chromap --compile -i -r ref.fa -o ref.index` previews
the invocation. Check the actual output path after running it.

Both wrapper forms pass shell text. The calling shell removes ordinary
quotes before that text is evaluated. For example, `-o "out name.idx"`
can return success and write to `out`, overwriting an existing file there.
Direct Chromap accepts the full filename as one argument. Prefer simple
names. To preserve the quotes inside either wrapper form in a POSIX shell,
use `-o '"out name.idx"'`.

Run from the directory containing the inputs or add a read-only directory
to the relevant backend arguments. Append `-v /data:/fixture:ro` to
`TAFFISH_DOCKER_RUN_ARGS` or `TAFFISH_PODMAN_RUN_ARGS`, or append
`--bind /data:/fixture:ro` to `TAFFISH_APPTAINER_RUN_ARGS`. Read
`/fixture/ref.fa` and place outputs in the writable working directory.

### TAFFISH help

```sh
taf-chromap-v0.3.3-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/chromap/0.3.3-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

### Output checks

- The default paired output has one row per retained fragment. Bulk
  `--TagAlign` on the example files yielded seven fields for single reads
  and alternating six and seven for pairs. Inspect widths before using a
  parser that assumes a fixed field count.
- The `--pairs` and Hi-C headers now name ten columns. Both `mapq1` and
  `mapq2` use the same mapping score. Update readers expecting eight fields.
  Single-end Hi-C and pairs output are unavailable.
- For cell barcodes use `-b bc.fq` in read order, with
  `--barcode-whitelist allow.txt` for correction. See the manual for
  `--read-format`, `--barcode-translate` and chromosome ordering.
- Read the `--summary` CSV header and include any `non-whitelist` row
  when checking totals. By default the CSV has nine columns. With
  `--turn-off-num-uniq-cache-slots`, paired-end summaries drop the last
  column (`numcacheslots`) and have eight. Single-end summaries keep all
  nine, with or without barcodes. For eight columns, skip `numcacheslots`
  by name when reading the file.
- Single-end summaries ignore custom coefficients from `--frip-est-params`.
  For both single-end and paired-end reads, when `fric` is zero, Chromap
  writes zero to `estfrip` without evaluating the model.

## Technical Details

Release: [v0.3.3-r1](https://github.com/taffish/chromap/tree/v0.3.3-r1) · [Package manifest](https://github.com/taffish/chromap/blob/c7189d960ec72e60d6df20a6da2910346737e83f/taffish.toml) · Image: `ghcr.io/taffish/chromap:0.3.3-r1`

<details>
<summary>Package overview</summary>

`chromap` packages [Chromap](https://github.com/haowenz/chromap) for TAFFISH.

The `chromap` tool provides `taf-chromap` version `0.3.3-r1`.
The wrapper uses Apache-2.0 and Chromap uses MIT.

</details>

<details>
<summary>Installation notes and alternatives</summary>

Run `taf update` and
`taf install chromap 0.3.3-r1`. Check `taf-chromap --version` or use
`taf-chromap-v0.3.3-r1` to select that wrapper explicitly. Before going
offline, make sure your backend has the local image
`ghcr.io/taffish/chromap:0.3.3-r1` or its matching Apptainer SIF.

</details>

<details>
<summary>What This App Packages</summary>

This app packages upstream Chromap 0.3.3, runtime `0.3.3-r526`, as a TAFFISH
tool app. Chromap is an ultrafast aligner and preprocessing tool for chromatin
profiling reads, with presets for ATAC-seq/scATAC-seq, ChIP-seq, and Hi-C.

The container builds the official `v0.3.3` source archive in Debian 12 and
installs the upstream `chromap` executable, man page, HTML documentation,
license, and upstream tiny test fixtures.

</details>

<details>
<summary>Scope</summary>

| Task | Inputs and outputs | Scope |
| --- | --- | --- |
| Index | Reference FASTA to Chromap index | Build with `-i`. Keep the reference with its matching index. |
| Mapping | Single or paired FASTA/FASTQ, plain or gzip | Default fragment intervals, explicit BED, SAM or TagAlign. Check the field counts below. |
| Presets | `atac`, `chip`, `hic` | Hi-C needs two mates. Read the memory note before using the other two presets. |
| Cell barcodes | Ordered barcode reads and optional whitelist, format or translation files | The user supplies these files. Read the summary together with the output. |
| Offline check | `chromap-smoke.sh` | Uses the tiny examples in a temporary directory. |

Bring your own reference, reads and any barcode or chromosome order files.
The image has no production references, assay databases, peak sets, samtools,
pairix, bgzip/tabix, peak callers, plotting tools or downstream frameworks.

</details>

<details>
<summary>Container Contents</summary>

- `chromap`: upstream Chromap executable
- `chromap-smoke.sh`: offline smoke test using upstream tiny fixtures
- `/usr/local/share/doc/chromap/`: upstream README and HTML manual
- `/usr/local/share/man/man1/chromap.1`: upstream man page
- `/usr/local/share/licenses/chromap/LICENSE`: upstream MIT license. Adjacent files hold component notices
- `/usr/local/share/chromap/testdata/`: upstream tiny `ref.fa`, `read1.fq`,
  and `read2.fq`

The runtime requests these Debian packages.

- `bash`
- `gzip`
- `libgcc-s1`
- `libgomp1`
- `libstdc++6`
- `zlib1g`

</details>

<details>
<summary>Platforms and offline checks</summary>

The upstream build uses SSE4.1. This image targets `linux/amd64`.
Docker and Podman request that platform automatically. Other CPUs require
working emulation. Set `TAFFISH_CONTAINER_BACKEND` to `docker`, `podman`
or `apptainer` and run `taf-chromap -- --version` to check the environment.

| Environment | Local software checks with bundled examples |
| --- | --- |
| Native Linux amd64 with Docker, Podman or Apptainer | Offline checks, paired mapping, summary, SAM and Hi-C passed. See the separate preset memory limits above. |
| Apple silicon with Docker amd64 emulation | Offline checks and paired mapping with summary passed. |
| Apple silicon with a 2 GiB Podman VM under amd64 emulation | Version and index checks passed. Paired smoke was killed for lack of memory. A read-only index destination produced an assertion and required a manual stop. Verify job termination, choose a writable path and use native amd64 or Docker with sufficient memory for mapping. |

`taf-chromap chromap-smoke.sh` uses temporary files to check the runtime
version, help, index creation, paired mapping,
summary CSV, SAM, Hi-C pairs and gzip input offline. The manifest and
image build check OpenMP and zlib links separately. These small checks
cover software behavior only.

</details>

<details>
<summary>Maintainer Notes</summary>

The Dockerfile pins the Debian 12-slim index and verifies the upstream
source archive, runtime version, help, libraries and smoke test. Build
with the App root as the context. Run `taf check`, `taf build` and
`taf check` again when updating the wrapper.

```sh
docker build --platform linux/amd64 -t ghcr.io/taffish/chromap:0.3.3-r1 -f docker/Dockerfile .
docker run --rm --platform linux/amd64 --network none ghcr.io/taffish/chromap:0.3.3-r1 chromap-smoke.sh
```

</details>

## Troubleshooting

### Memory and failure recovery

`--preset atac` and `--preset chip` select `--low-mem`. The merge step
for BED or TagAlign can allocate about 10 GiB on top of other memory,
even on tiny input. An uncapped native `atac` test was killed for lack
of memory. With a 5 GiB limit both default BED presets failed with
`std::bad_alloc` in direct Chromap and via the wrapper, leaving empty
outputs and temporary data. Use ample headroom and check that the final
merge finished. If SAM suits your downstream reader, `--SAM` changes the
output format and passed the same small test. These observations give
no general minimum memory requirement.

Check that `-1` names a readable file and that the filename is nonempty.
Use separate, new paths for `-o` and `--summary`. In Docker tests on Apple
silicon under amd64 emulation, both direct Chromap and the wrapper exited
with status 0 in two cases that lost data.

- In a single-end run, Chromap received an empty string for `-1`, read
  zero records and truncated the existing `-o` file to zero bytes. In a
  separate test with only outer shell quotes, the wrapper dropped the
  empty argument. Chromap then received `-x` immediately after `-1` and
  exited with status 255.
- In a paired-end run, `-o` and `--summary` pointed to the same file.
  Only BED remained. Separate paths produced both BED and CSV.

Even after a successful exit, compare the reported read count with the
input and inspect each requested output.

Chromap can also replace an existing file or truncate it before detecting
a late error, including unequal read counts. Reserve the output prefix
for a single job. Missing indexes or unwritable destinations can trigger
an assertion.
Check that the index exists and the destination is writable. A progress
message such as "Mapped all reads" can precede failure. Confirm the exit
status, file sizes, headers and counts. Keep original inputs, isolate
partial results including `OUTPUT.temp0`, and retry in a new directory.

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: MIT.

The TAFFISH package is licensed under Apache-2.0.

Upstream Chromap is distributed under the MIT license. Cite Chromap according to
upstream guidance.

- Zhang et al. 2021, "Fast alignment and preprocessing of chromatin profiles
  with Chromap", doi:10.1038/s41467-021-26865-w
- Ahmed et al. 2025, "Quality control of single-cell ATAC-seq data without peak
  calling using Chromap", doi:10.1101/2025.07.15.664951

### Upstream

- Homepage/manual: <https://haowenz.github.io/chromap/>
- Source: <https://github.com/haowenz/chromap>
- Release: <https://github.com/haowenz/chromap/releases/tag/v0.3.3>
- Source archive: <https://github.com/haowenz/chromap/archive/refs/tags/v0.3.3.tar.gz>
- Source SHA256: `03b3ea133869ad564871c4ed98c15b41408b689709e4ed4629dfbc5797d52247`
- Upstream license: MIT

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
