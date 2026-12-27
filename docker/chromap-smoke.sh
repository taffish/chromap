#!/usr/bin/env bash
set -euo pipefail
if [ "${CHROMAP_SMOKE_TRACE:-0}" = "1" ]; then
  set -x
fi

version="${CHROMAP_RUNTIME_VERSION:-0.3.3-r526}"
testdata="${CHROMAP_TESTDATA_DIR:-/usr/local/share/chromap/testdata}"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/taf-chromap-smoke.XXXXXX")"
trap 'rm -rf "${tmp}"' EXIT

cp "${testdata}/ref.fa" "${testdata}/read1.fq" "${testdata}/read2.fq" "${tmp}/"
cd "${tmp}"

chromap -v 2>&1 | grep -Fx "${version}" >/dev/null
chromap -h 2>&1 | grep -F "Fast alignment and preprocessing of chromatin profiles" >/dev/null
chromap -h 2>&1 | grep -F -- "--preset" >/dev/null
chromap -h 2>&1 | grep -F -- "--summary" >/dev/null

chromap -i -r ref.fa -o ref.index > index.log 2>&1
test -s ref.index
grep -F "#seq:" index.log >/dev/null

chromap -x ref.index -r ref.fa -1 read1.fq -2 read2.fq -q 0 -o aln.bed --summary summary.csv > bed.log 2>&1
test -s aln.bed
test -s summary.csv
grep -F "total" summary.csv >/dev/null

chromap -x ref.index -r ref.fa -1 read1.fq -2 read2.fq -q 0 --SAM -o aln.sam > sam.log 2>&1
grep -F "@SQ" aln.sam >/dev/null
grep -F "simulated.1" aln.sam >/dev/null

chromap --preset hic -x ref.index -r ref.fa -1 read1.fq -2 read2.fq -q 0 -o aln.pairs > pairs.log 2>&1
test -s aln.pairs
grep -Fx "#columns: readID chrom1 pos1 chrom2 pos2 strand1 strand2 pair_type mapq1 mapq2" aln.pairs >/dev/null

gzip -c read1.fq > read1.fq.gz
gzip -c read2.fq > read2.fq.gz
chromap -x ref.index -r ref.fa -1 read1.fq.gz -2 read2.fq.gz -q 0 --SAM -o gz.sam > gz.log 2>&1
grep -F "simulated.1" gz.sam >/dev/null
