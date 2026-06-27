taf-chromap 0.3.2-r1

Purpose:
  TAFFISH wrapper for Chromap, an ultrafast aligner and preprocessing tool for
  chromatin profiling reads. This app packages upstream Chromap 0.3.2,
  runtime version 0.3.2-r518.

Usage:
  taf-chromap -- --help
  taf-chromap -i -r ref.fa -o ref.index
  taf-chromap -x ref.index -r ref.fa -1 read1.fq -2 read2.fq -o aln.bed
  taf-chromap chromap [CHROMAP-ARGS...]

Common workflows:
  taf-chromap -i -r ref.fa -o ref.index
  taf-chromap --preset atac -x ref.index -r ref.fa -1 r1.fq.gz -2 r2.fq.gz -o atac.bed
  taf-chromap --preset chip -x ref.index -r ref.fa -1 r1.fq.gz -2 r2.fq.gz -o chip.bed
  taf-chromap --preset hic -x ref.index -r ref.fa -1 r1.fq.gz -2 r2.fq.gz -o hic.pairs
  taf-chromap -x ref.index -r ref.fa -1 r1.fq -2 r2.fq --SAM -o aln.sam
  taf-chromap -x ref.index -r ref.fa -1 r1.fq -2 r2.fq --summary qc.csv -o aln.bed

Packaged commands:
  chromap            upstream Chromap executable
  chromap-smoke.sh   bundled offline smoke test using upstream tiny fixtures

Upstream help and version:
  taf-chromap -- --help
  taf-chromap -- --version
  taf-chromap chromap -h
  taf-chromap chromap -v

Inputs:
  ref.fa             reference genome FASTA used for index building and mapping
  ref.index          Chromap index built from the same reference and parameters
  read1/read2.fq     single-end or paired-end FASTQ/FASTA reads; gzip is supported
  barcode files      optional scATAC barcode reads, whitelist, format and translation files

Key outputs:
  BED/BEDPE          default fragment-style output for ATAC-seq and ChIP-seq
  pairs              Hi-C pairs output with --preset hic
  SAM                optional SAM output with --SAM, but upstream notes it is slower
  summary CSV        mapping and QC metrics from --summary

Platform and resources:
  image: ghcr.io/taffish/chromap:0.3.2-r1
  native platform: linux/amd64
  reason: upstream 0.3.2 Makefile builds with -msse4.1
  references/databases: none bundled; provide reference FASTA and read inputs yourself

Boundaries:
  - Build the index before mapping; -k, -w, -H and --min-frag-length choices are
    baked into the index and cannot be changed later for that index.
  - Use separate indexes for different data types or indexing parameters.
  - This image includes Chromap, upstream docs, man page, license and tiny tests.
  - It does not include reference genomes, peak callers, downstream scATAC
    analysis frameworks, samtools, pairix, bgzip/tabix or plotting tools.
  - For BAM/CRAM conversion, indexing, sorting, peak calling and visualization,
    use dedicated TAFFISH tools or flows.

Detailed documentation:
  https://haowenz.github.io/chromap/
  https://github.com/haowenz/chromap

Wrapper options:
  taf-chromap --help       Show this TAFFISH help.
  taf-chromap --version    Show TAFFISH wrapper version.
  taf-chromap --compile    Compile the TAFFISH wrapper.
  taf-chromap -- --help    Pass option-leading arguments to Chromap.

Notes:
  Runtime work is offline. Paths should be visible from the current directory or
  from mounted user paths provided through the TAFFISH backend.
