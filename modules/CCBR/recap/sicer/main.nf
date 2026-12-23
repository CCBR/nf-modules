process RECAP_SICER {
    tag { meta.id }
    label 'process_single'
    container 'nciccbr/recap:v0.4.0'

    input:
    tuple val(meta), path(chip), path(control)
    val(species)

    output:
    tuple val(meta), path("${task.ext.prefix ?: meta.id}/SICER_RECAP/*-islands-summary"), emit: recap
    tuple val("${task.process}"), val('sicer2'), eval('python3 -c "from importlib.metadata import version; print(version(\'SICER2\'))"'), topic: versions, emit: versions_sicer2
    tuple val("${task.process}"), val('recap'), eval('grep -m1 "^our .version" "$(command -v RECAP.pl)" | tr -dc 0-9.'), topic: versions, emit: versions_recap

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: '-m unequal -b 1 -s 20241211'
    def args2 = task.ext.args2 ?: '-w 200 -g 600'
    def prefix = task.ext.prefix ?: meta.id
    """
    method=unequal
    bootstrap=1
    seed=20241211
    set -- ${args}
    while [[ \$# -gt 0 ]]; do
        case "\$1" in
            -m|--method) method="\$2"; shift 2 ;;
            -b|--bootstrap) bootstrap="\$2"; shift 2 ;;
            -s|--seed) seed="\$2"; shift 2 ;;
            *) echo "ERROR: unsupported RECAP re-mix option: \$1" >&2; exit 1 ;;
        esac
    done

    run_sicer() {
        local treatment="\$1" control="\$2" outdir="\$3" table="\$4"
        mkdir -p "\$outdir"
        sicer -t "\$treatment" -c "\$control" -s "${species}" ${args2} -cpu ${task.cpus} -fdr 1 -o "\$outdir"
        # SICER summaries have no header; add one so RECAP and BED conversion can identify the columns.
        {
            printf 'chrom\\tstart\\tend\\tChIP_island_read_count\\tCONTROL_island_read_count\\tp_value\\tfold_change\\tFDR\\n'
            cat "\$outdir"/*-islands-summary
        } > "\$table"
    }

    mkdir -p "${prefix}/re-mix" "${prefix}/SICER_original" "${prefix}/SICER_re-mix" "${prefix}/SICER_RECAP"
    run_sicer "${chip}" "${control}" sicer_original "${prefix}/SICER_original/${chip.baseName}.txt"
    summary_name=\$(basename sicer_original/*-islands-summary)

    # RECAP_Re-Mix.sh reuses one random stream for every bootstrap, so use a distinct seed for each re-mix.
    for (( i=1; i<=bootstrap; i++ )); do
        mkdir -p "remix_\$i"
        RECAP_Re-Mix.sh \\
            -i "\$PWD" \\
            -t "${chip}" \\
            -c "${control}" \\
            -o "\$PWD/remix_\$i" \\
            -m "\$method" \\
            -b 1 \\
            -s "\$(( seed + i - 1 ))"
        mv "remix_\$i/re-mix/${chip.baseName}.bootstrap_1.bed" "${prefix}/re-mix/${chip.baseName}.bootstrap_\$i.bed"
        mv "remix_\$i/re-mix/${control.baseName}.bootstrap_1.bed" "${prefix}/re-mix/${control.baseName}.bootstrap_\$i.bed"
        rm -r "remix_\$i"
        run_sicer \\
            "${prefix}/re-mix/${chip.baseName}.bootstrap_\$i.bed" \\
            "${prefix}/re-mix/${control.baseName}.bootstrap_\$i.bed" \\
            "sicer_remix_\$i" \\
            "${prefix}/SICER_re-mix/${chip.baseName}.bootstrap_\$i.txt"
    done

    # RECAP.pl over-weights earlier bootstraps when given several files, so pool all re-mixed tables into one.
    mkdir -p pooled
    {
        head -n 1 "${prefix}/SICER_original/${chip.baseName}.txt"
        for table in "${prefix}"/SICER_re-mix/*.txt; do
            tail -n +2 "\$table"
        done
    } > pooled/remix.bootstrap_pooled

    RECAP.pl \\
        --dirOrig "\$PWD/${prefix}/SICER_original" \\
        --nameOrig "${chip.baseName}.txt" \\
        --dirRemix "\$PWD/pooled" \\
        --nameRemix remix \\
        --dirOutput "\$PWD/${prefix}/SICER_RECAP" \\
        --nameOutput "\${summary_name/${chip.baseName}/${chip.baseName}.RECAP.bootstrap_\$bootstrap}" \\
        --bootstrap 1 \\
        --header 1 \\
        --pvalCol 6 \\
        --delim t \\
        --software O
    """

    stub:
    def prefix = task.ext.prefix ?: meta.id
    """
    mkdir -p "${prefix}/SICER_RECAP"
    touch "${prefix}/SICER_RECAP/${chip.baseName}.RECAP.bootstrap_1-W200-G600-islands-summary"
    """
}
