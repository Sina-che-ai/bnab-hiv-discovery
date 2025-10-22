nextflow.enable.dsl=2

params.gex_reads = params.gex_reads ?: "data/gex_fastqs/*_{R1,R2}*.fastq.gz"
params.gex_index = params.gex_index ?: "conf/gex_index"
params.outdir    = params.outdir    ?: "results"
params.threads   = params.threads   ?: 8

Channel
  .fromFilePairs(params.gex_reads, flat: true)
  .set { gex_pairs }

process STARsolo {
  tag "${sid}"
  publishDir "${params.outdir}/starsolo_gex/${sid}", mode: 'copy'
  input:
    tuple val(sid), path(reads)
  output:
    path "Solo.out/*", emit: solo_out
  when:
    file("${params.gex_index}").exists()
  script:
    r1 = reads[0]
    r2 = reads[1]
    """
    STAR \
      --runThreadN ${params.threads} \
      --genomeDir ${params.gex_index} \
      --readFilesIn ${r1} ${r2} \
      --readFilesCommand zcat \
      --soloType CB_UMI_Simple \
      --soloCBstart 1 --soloCBlen 16 \
      --soloUMIstart 17 --soloUMIlen 12 \
      --soloStrand Forward \
      --soloFeatures Gene \
      --outFileNamePrefix ./ \
      --outSAMtype BAM SortedByCoordinate
    mkdir -p Solo.out
    mv -v Solo.out/* . || true
    """
}

workflow {
  gex_pairs.map { id, reads -> tuple(id, reads) } | STARsolo
}
