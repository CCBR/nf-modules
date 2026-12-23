process CUSTOM_PLOTPEAKWIDTHS {
    label 'process_single'
    container 'nciccbr/ccbr_r_4.3.0:v1'

    input:
    tuple val(sample_ids), val(peak_tools), path(peaks, stageAs: 'peaks*/*')

    output:
    path("peak_meta.tsv"), emit: peak_meta
    path("*.png")        , emit: plots
    tuple val("${task.process}"), val('r-base'), eval('R --version 2>&1 | head -n 1 | sed "s/^R version //; s/ .*//"'), topic: versions, emit: versions_r

    when:
    task.ext.when == null || task.ext.when

    script:
    def peak_list = peaks instanceof List ? peaks : [peaks]
    def sample_list = sample_ids instanceof List ? sample_ids : [sample_ids]
    def tool_list = peak_tools instanceof List ? peak_tools : [peak_tools]
    if (!(peak_list.size() == sample_list.size() && sample_list.size() == tool_list.size())) {
        error "CUSTOM_PLOTPEAKWIDTHS: sample_ids, peak_tools, and peaks must have the same length"
    }
    def to_r = { values -> values.collect { "\"${it}\"" }.join(', ') }
    def r_sample_ids = to_r(sample_list)
    def r_peak_tools = to_r(tool_list)
    def r_peak_files = to_r(peak_list)
    template 'plot_peak_widths.sh'

    stub:
    """
    touch peak_meta.tsv peak_widths_histogram.png
    """
}
