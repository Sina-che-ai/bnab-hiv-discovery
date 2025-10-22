# bnab-hiv-discovery

Space-aware Nextflow pipeline to run STARsolo on 10x 5' GEX. Heavy data lives on GPFS via symlinks.

## Quickstart (Hazel LSF)

```bash
export BASE="/gpfs_common/share03/crispr4sensor/$USER"
bsub -Is -q standard -n 8 -M 32000 -R "rusage[mem=32000]" -W 12:00 bash
# inside:
export JAVADIR="$(basename "$(ls -d $BASE/bnab-hiv-discovery/tools/*jdk* 2>/dev/null | head -n1)")"
export JAVA_HOME="$BASE/bnab-hiv-discovery/tools/$JAVADIR"
export PATH="$JAVA_HOME/bin:$BASE/bnab-tools/bin:$PATH"
export NXF_HOME="$BASE/.nextflow"
cd ~/bnab-hiv-discovery
nextflow run nf/main.nf -resume -profile lsf
