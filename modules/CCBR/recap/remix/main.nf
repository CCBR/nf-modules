process RECAP_REMIX {
    tag { meta.id }
    label 'process_single'
    container 'nciccbr/recap:v0.4.0'

    input:
    tuple val(meta), path(chip), path(control)

    output:
    tuple val(meta), path("re-mix/${chip.baseName}.bootstrap_*.bed"), path("re-mix/${control.baseName}.bootstrap_*.bed"), emit: remix
    tuple val("${task.process}"), val('recap_remix'), eval('grep -m1 "^VERSION=" "$(command -v RECAP_Re-Mix.sh)" | tr -dc 0-9.'), topic: versions, emit: versions_recap

    when:
    task.ext.when == null || task.ext.when

    script:
    def args = task.ext.args ?: '-m unequal -b 1 -s 20241211'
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

    # RECAP_Re-Mix.sh reuses one random stream for every bootstrap, so use a distinct seed for each re-mix.
    mkdir -p re-mix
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
        mv "remix_\$i/re-mix/${chip.baseName}.bootstrap_1.bed" "re-mix/${chip.baseName}.bootstrap_\$i.bed"
        mv "remix_\$i/re-mix/${control.baseName}.bootstrap_1.bed" "re-mix/${control.baseName}.bootstrap_\$i.bed"
        rm -r "remix_\$i"
    done
    """

    stub:
    """
    mkdir -p re-mix
    touch "re-mix/${chip.baseName}.bootstrap_1.bed" "re-mix/${control.baseName}.bootstrap_1.bed"
    """
}
