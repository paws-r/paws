# Run reverse dependency checks from scratch for a package.
# The package directory is provided as a command line argument (default: paws.common).
# e.g. `Rscript script/revdep.R paws.common`

args <- commandArgs(trailingOnly = TRUE)
pkg <- if (length(args)) args[[1]] else "paws.common"

# R CMD check needs source packages, so don't use a repository that serves binaries
options(repos = c(CRAN = "https://cloud.r-project.org"))

# revdepcheck reads DESCRIPTION from the working directory when a check returns no
# result (e.g. a timeout), so run from inside the package
setwd(pkg)

crancache::crancache_clean() # drop any cached binaries (clears the whole crancache)
revdepcheck::revdep_reset() # drop previous results so everything is rechecked
revdepcheck::revdep_check(
  num_workers = 4,
  timeout = as.difftime(30, units = "mins")
)

# revdepcheck reports a package as OK when old and new fail the same way,
# so fail loudly if binaries were checked
logs <- Sys.glob("revdep/checks/*/*/*.Rcheck/00check.log")
is_binary <- vapply(
  logs,
  function(log) any(grepl("Only *source* packages", readLines(log), fixed = TRUE)),
  logical(1)
)
if (any(is_binary)) {
  stop("Binary packages were downloaded, so the revdep results are invalid.")
}
