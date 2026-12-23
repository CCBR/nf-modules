process RECAP_DIFFREPS {
    tag { meta.id }
    label 'process_single'
    container 'nciccbr/recap:v0.4.0'

    input:
    tuple val(meta), path(chip), path(control)
    path(chrom_sizes)

    output:
    tuple val(meta), path("${task.ext.prefix ?: meta.id}/diffReps_RECAP/*.txt"), emit: recap
    tuple val("${task.process}"), val('diffreps'), eval('grep -m1 "^our .VERSION" "$(command -v diffReps.pl)" | tr -dc 0-9.'), topic: versions, emit: versions_diffreps
    tuple val("${task.process}"), val('recap'), eval('grep -m1 "^our .version" "$(command -v RECAP.pl)" | tr -dc 0-9.'), topic: versions, emit: versions_recap

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: '-m unequal -b 1 -s 20241211'
    def args2 = task.ext.args2 ?: '-meth gt --mode n --nohs --noanno --nsd 20'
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

    run_diffreps() {
        diffReps.pl \\
            --treatment "\$1" \\
            --control "\$2" \\
            --chrlen "${chrom_sizes}" \\
            ${args2} \\
            --nproc ${task.cpus} \\
            --pval 1 \\
            --report "\$3"
    }

    header_lines() {
        grep -n -m1 '^Chrom' "\$1" | cut -d: -f1
    }

    mkdir -p "${prefix}/re-mix" "${prefix}/diffReps_original" "${prefix}/diffReps_re-mix" "${prefix}/diffReps_RECAP"
    run_diffreps "${chip}" "${control}" "${prefix}/diffReps_original/${chip.baseName}.txt"
    header=\$(header_lines "${prefix}/diffReps_original/${chip.baseName}.txt")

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
        run_diffreps \\
            "${prefix}/re-mix/${chip.baseName}.bootstrap_\$i.bed" \\
            "${prefix}/re-mix/${control.baseName}.bootstrap_\$i.bed" \\
            "${prefix}/diffReps_re-mix/${chip.baseName}.bootstrap_\$i.txt"
    done

    # RECAP.pl over-weights earlier bootstraps when given several files, so pool all re-mixed tables into one.
    mkdir -p pooled
    {
        head -n "\$header" "${prefix}/diffReps_original/${chip.baseName}.txt"
        for table in "${prefix}"/diffReps_re-mix/*.txt; do
            tail -n +\$(( \$(header_lines "\$table") + 1 )) "\$table"
        done
    } > pooled/remix.bootstrap_pooled

    RECAP.pl \\
        --dirOrig "\$PWD/${prefix}/diffReps_original" \\
        --nameOrig "${chip.baseName}.txt" \\
        --dirRemix "\$PWD/pooled" \\
        --nameRemix remix \\
        --dirOutput "\$PWD/${prefix}/diffReps_RECAP" \\
        --nameOutput "${chip.baseName}.RECAP.bootstrap_\$bootstrap.txt" \\
        --bootstrap 1 \\
        --header "\$header" \\
        --pvalCol 13 \\
        --delim t \\
        --software D
    """

    stub:
    def prefix = task.ext.prefix ?: meta.id
    """
    mkdir -p "${prefix}/diffReps_RECAP"
    touch "${prefix}/diffReps_RECAP/${chip.baseName}.RECAP.bootstrap_1.txt"
    """
}
