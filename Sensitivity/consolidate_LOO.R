# Consolidates output from LOO analysis

### Set up directories
root_dir <- "."
iterations_dir <- file.path(root_dir, "iterations")
results_dir <- file.path(
    root_dir,
    "consolidated_results"
)

dir.create(
    results_dir,
    recursive = TRUE,
    showWarnings = FALSE
)

### Import results

manifest_file <- file.path(
    results_dir,
    "manifest.tsv"
)

manifest <- read.delim(
    manifest_file,
    stringsAsFactors = FALSE
)

iter_dirs <- list.dirs(
    iterations_dir,
    recursive = FALSE,
    full.names = TRUE
)

### Helper functions 
read_loo_file <- function(file) {
  
    dat <- read.table(
        file,
        header = TRUE,
        sep = "",
        stringsAsFactors = FALSE,
        check.names = FALSE,
        quote = "",
        comment.char = "",
        fill = TRUE,
        na.strings = "NA"
    )
    return(dat)
}

add_loo_metadata <- function(dat, excluded_sample, source_file) {
    manifest_idx <- match(
        excluded_sample,
        manifest$excluded_sample
    )
  retained <- as.integer(manifest$retained_samples[manifest_idx])
  status <- as.character(manifest$status[manifest_idx])

  metadata <- data.frame(
      individual_left_out = rep(
          excluded_sample,
          nrow(dat)
        ),
        retained_samples = rep(
          retained,
          nrow(dat)
        ),
        iteration_status = rep(
          status,
          nrow(dat)
        ),
        source_file = rep(
          basename(source_file),
          nrow(dat)
        ),
        stringsAsFactors = FALSE
    )
    return(
        cbind(metadata, dat)
    )
}

bind_rows_fill <- function(data_list) {
    data_list <- Filter(
      function(x) !is.null(x),
      data_list
    )
    all_columns <- unique(
        unlist(
            lapply(data_list, names)
        )
    )
    data_list <- lapply(
        data_list,
        function(dat) {
            missing_columns <- setdiff(
                all_columns,
                names(dat)
            )
            for (column in missing_columns) {
                dat[[column]] <- NA
            }
            dat <- dat[, all_columns, drop = FALSE]
            return(dat)
        }
    )
    return(
        do.call(rbind, data_list)
    )
}

collect_loo_output <- function(
    subdirectory,
    filename,
    output_filename,
    analysis_name
) {
    collected <- list()
    file_status <- list()
    for (iter_dir in iter_dirs) {
        excluded_sample <- sub(
            "^exclude_",
            "",
            basename(iter_dir)
        )
        input_file <- file.path(
            iter_dir,
            subdirectory,
            filename
        )
      
        result <- tryCatch(
            read_loo_file(input_file),
            error = function(e) e
        )

        if (inherits(result, "error")) {

            file_status[[length(file_status) + 1]] <- data.frame(
                individual_left_out = excluded_sample,
                analysis = analysis_name,
                expected_file = input_file,
                file_status = "ERROR",
                n_rows = 0,
                details = conditionMessage(result),
                stringsAsFactors = FALSE
            )

            next
        }

        if (is.null(result) || nrow(result) == 0) {

            file_status[[length(file_status) + 1]] <- data.frame(
                individual_left_out = excluded_sample,
                analysis = analysis_name,
                expected_file = input_file,
                file_status = "EMPTY",
                n_rows = 0,
                details = "",
                stringsAsFactors = FALSE
            )

            next
        }

        result <- add_loo_metadata(
            result,
            excluded_sample,
            input_file
        )

        collected[[length(collected) + 1]] <- result

        file_status[[length(file_status) + 1]] <- data.frame(
            individual_left_out = excluded_sample,
            analysis = analysis_name,
            expected_file = input_file,
            file_status = "READ",
            n_rows = nrow(result),
            details = "",
            stringsAsFactors = FALSE
        )

        message(
            "  ",
            excluded_sample,
            ": ",
            nrow(result),
            " rows"
        )
    }

  combined <- bind_rows_fill(collected)

    # Export combined results.

  output_file <- file.path(results_dir,output_filename)
  write.table(
            combined,
            file = output_file,
            sep = "\t",
            quote = FALSE,
            row.names = FALSE,
            na = "NA"
        )

    return(
        bind_rows_fill(file_status)
    )
}

### Pull PLINK data

status_list <- list()

status_list[[length(status_list) + 1]] <- collect_loo_output(
    subdirectory = "ROH",
    filename = "SNPS_092225_gt_maf.het",
    output_filename = "plink_heterozygosity_long.tsv",
    analysis_name = "PLINK_HET"
)

### Pull ROH data 

status_list[[length(status_list) + 1]] <- collect_loo_output(
    subdirectory = "ROH",
    filename = "SNPS_092225_gt_maf.hom",
    output_filename = "roh_segments_long.tsv",
    analysis_name = "ROH_SEGMENTS"
)

status_list[[length(status_list) + 1]] <- collect_loo_output(
    subdirectory = "ROH",
    filename = "SNPS_092225_gt_maf.hom.indiv",
    output_filename = "roh_individual_summary_long.tsv",
    analysis_name = "ROH_INDIVIDUAL"
)

### Pull VCFtools data
status_list[[length(status_list) + 1]] <- collect_loo_output(
    subdirectory = "VCFTools",
    filename = "het.het",
    output_filename = "vcftools_heterozygosity_long.tsv",
    analysis_name = "VCFTOOLS_HET"
)

### Status update
file_status_all <- bind_rows_fill(status_list)

write.table(
    file_status_all,
    file = file.path(
        results_dir,
        "consolidation_file_status.tsv"
    ),
    sep = "\t",
    quote = FALSE,
    row.names = FALSE,
    na = "NA"
)
