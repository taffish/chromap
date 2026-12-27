taf-chromap 0.3.3-r1

Chromap 0.3.3-r526 indexes a reference and maps chromatin profiling reads.
Use a new writable working directory. Bring your own reference FASTA and
matching FASTA or FASTQ reads. Gzip input is supported. No production data
or database is included. The bundled test uses only tiny example files.

Usage:
  taf-chromap --help                 Installed TAFFISH help
  taf-chromap --version              Wrapper version
  taf-chromap --compile -i -r ref.fa -o ref.index
  taf-chromap -- --help              Upstream help
  taf-chromap -- --version           Upstream version
  taf-chromap chromap -h             Explicit upstream command
  taf-chromap chromap-smoke.sh       Offline check using temporary files

Start with ref.fa, read1.fq and, for pairs, read2.fq in the current directory.
Build an index before mapping. Keep the exact reference with its index.
Choose -k, -w or --min-frag-length at build time. Rebuild to change them.

  taf-chromap -i -r ref.fa -o ref.index
  taf-chromap -x ref.index -r ref.fa -1 read1.fq -o single.bed
  taf-chromap -x ref.index -r ref.fa -1 read1.fq -2 read2.fq -o aln.bed
  taf-chromap -x ref.index -r ref.fa -1 read1.fq -2 read2.fq --summary full.csv --BED -o full.bed
  taf-chromap -x ref.index -r ref.fa -1 read1.fq -2 read2.fq --SAM -o aln.sam

The default paired output is one fragment per row. For cell barcodes pass
-b bc.fq with entries in read order. Supply --barcode-whitelist allow.txt
for correction. Include any non-whitelist row in summary totals. See the
manual for --read-format, --barcode-translate and chromosome order files.
Read the --summary CSV header. With --turn-off-num-uniq-cache-slots,
paired summaries drop numcacheslots (9 columns to 8). Single-end summaries
keep all 9 and ignore --frip-est-params. Skip numcacheslots by name if
needed. In both modes, when fric is zero, Chromap writes zero to estfrip
without evaluating the model.

With compressed paired reads, the Hi-C preset produces pairs output.
  taf-chromap --preset hic -x ref.index -r ref.fa -1 read1.fq.gz -2 read2.fq.gz -o hic.pairs
Read the ten columns from the header. Both trailing MAPQ fields contain
the same mapping score. Single-end pairs output is unavailable.
For bulk --TagAlign, check field counts before passing rows to a reader.
Single-end rows have seven fields. Paired rows alternate six and seven.

Memory and output safety
  The atac and chip presets enable --low-mem. Merging BED or TagAlign
  runs can allocate about 10 GiB in addition to other memory even on
  tiny inputs. Use a host with ample headroom. For SAM output, add --SAM
  to these presets. This changes the output format. In a 5 GiB test
  both default BED presets failed with bad_alloc and left empty files
  and temporary data. A "Mapped all reads" message can precede failure.
  An uncapped native atac test was also killed by the host OOM killer.
  The paired smoke check ran out of memory under amd64 emulation in a
  2 GiB Podman VM. Use native amd64 or Docker with adequate memory.

  Use a nonempty filename for -1 and distinct new paths for -o and --summary.
  In Docker tests on Apple silicon (amd64 emulation), direct and wrapped
  Chromap both received an empty string for -1, read zero records and
  emptied the existing -o file (exit 0). With outer quotes alone, the
  wrapper dropped the empty argument in a separate test (exit 255).
  A shared -o and --summary path left only BED with or without the wrapper
  (exit 0). Check the read count and both files even on success.
  Never share an output prefix. Check input counts first. Chromap can
  overwrite files or truncate -o before reporting unequal read counts.
  Check exit status, keep originals, isolate OUTPUT.temp0 and other
  temporary files, and retry in a fresh directory after a failure.
  Missing indexes and unwritable outputs can end in an assertion.
  Check that the index exists and the destination is writable.
  In the 2 GiB Podman VM, an index write to a read-only mount reported
  an assertion and required a manual stop. Check that the job has exited.

  Both wrapper forms (options first or explicit chromap) use shell text.
  Prefer simple names. Even -o "out name.idx" can exit successfully and
  write to out, potentially replacing that file. Check the actual path.
  For the literal name out name.idx in a POSIX shell, retain inner quotes.
  taf-chromap -i -r ref.fa -o '"out name.idx"'

Choose a backend with a local image or SIF before working offline.
  TAFFISH_CONTAINER_BACKEND=docker taf-chromap -- --version
  TAFFISH_CONTAINER_BACKEND=podman taf-chromap -- --version
  TAFFISH_CONTAINER_BACKEND=apptainer taf-chromap -- --version
Native image platform is linux/amd64 with SSE4.1. Docker and Podman
request amd64 automatically. Other host CPUs require working emulation.
Use paths inside the bound working directory. For additional read-only
inputs, append -v /data:/fixture:ro to TAFFISH_DOCKER_RUN_ARGS or
TAFFISH_PODMAN_RUN_ARGS, or --bind /data:/fixture:ro to
TAFFISH_APPTAINER_RUN_ARGS. Use /fixture/ref.fa in the container.

Manual and examples
  https://haowenz.github.io/chromap/
  https://github.com/haowenz/chromap
