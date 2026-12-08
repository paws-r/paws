# Get combined code coverage for one or more directories and upload to Codecov.
# Passing more than one directory needs covr >= 4.1.0.
# Directories are provided as command line arguments.
# e.g. `Rscript script/codecov.R paws.common make.paws`

args <- commandArgs(trailingOnly = TRUE)

coverage <- covr::package_coverage(args)

covr::codecov(coverage = coverage)
