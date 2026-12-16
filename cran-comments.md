## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new release.

## Test environments

* Local: Linux Mint 22.1 (Ubuntu 24.04 base), R 4.6.2
* win-builder: R-devel
* R-hub (linux, macos-arm64, windows)

## Notes for the reviewers
latter depends on 'torch', which needs LibTorch. When LibTorch is not installed,
tests are skipped. Examples run only inside if (torch::torch_is_installed()) 
and the vignette is not evaluated. All tests, examples and the vignette were run
locally with LibTorch on CPU and GPU.

Possibly misspelled words in DESCRIPTION: Bahri, Yoon, Uçar, VIME, SubTab,
et al. are author names, method names and "et al." in the references. They are
spelled correctly.

