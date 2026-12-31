.PHONY: restore inputs analysis test lint check ci-docker naes originals
restore:
	Rscript --vanilla -e 'if (!requireNamespace("renv", quietly = TRUE)) install.packages("renv", repos = "https://cloud.r-project.org"); renv::load(project = getwd()); renv::restore(prompt = FALSE)'
inputs:
	sh scripts/00_inputs.sh
originals:
	sh scripts/originals.sh
analysis: inputs
	Rscript scripts/99_run_all.R
test: analysis
	Rscript -e 'testthat::test_dir("tests/testthat", stop_on_failure = TRUE)'
lint:
	Rscript -e 'l <- unlist(lapply(c("R","scripts","tests"), lintr::lint_dir), recursive = FALSE); print(l); quit(status = as.integer(length(l) > 0))'
check: test lint
naes:
	Rscript scripts/07_naes.R
ci-docker: inputs
	docker run --rm -v "$(CURDIR):/source:ro" -w /project -v r_renv_cache:/root/.cache/R/renv \
		-e RENV_CONFIG_REPOS_OVERRIDE=https://packagemanager.posit.co/cran/latest \
		-e RENV_PATHS_LIBRARY=/project/library rocker/verse:4.6.0 bash -ec '\
		mkdir -p library data/raw renv tabs; cp /source/tabs/table7.csv tabs/; cp -R /source/{.Rprofile,.renvignore,.lintr,DESCRIPTION,Makefile,R,scripts,docs,tests} .; \
		cp /source/renv.lock .; cp /source/renv/{activate.R,settings.json} renv/; cp /source/data/raw/????.dta data/raw/; \
		make restore check'

.PHONY: workbook
workbook: analysis originals
	Rscript scripts/06_workbook.R

.PHONY: paper manuscript
paper: analysis
	$(MAKE) manuscript
manuscript:
	cd ms && latexmk -xelatex -interaction=nonstopmode -halt-on-error main.tex
