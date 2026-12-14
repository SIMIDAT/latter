
# latter

`latter` learns representations of tabular data without labels. It
trains a neural network, the encoder on a self-supervised task, and then
uses it to turn every row into a *latent representation*. The
representation can then be the input of any supervised model. This is
especially useful when there are many unlabeled rows and only a few
labeled ones.

The package is built on [torch](https://torch.mlverse.org/) and
[luz](https://mlverse.github.io/luz/), and fits into
[tidymodels](https://www.tidymodels.org/) through a `recipes` step.

It implements four methods:

| Method | Self-supervised task | Reference |
|----|----|----|
| `scarf()` | Contrastive learning between a row and a corrupted copy | Bahri et al. (2022) |
| `vime()` | Detect the corrupted values and reconstruct the original row | Yoon et al. (2020) |
| `binning()` | Predict the quantile bin of the original value of every column | Lee et al. (2024) |
| `subtab()` | Reconstruct the whole row from subsets of its columns | Ucar et al. (2021) |

## Installation

You can install the development version of `latter` from GitHub:

``` r
# install.packages("pak")
pak::pak("DaviddlR/latter")
```

`latter` needs LibTorch, which the `torch` package downloads the first
time it is loaded. You can also install it explicitly:

``` r
torch::install_torch()
```

## Quick example

Train an extractor on the numerical and categorical columns of a data
frame, excluding the target, and get the latent representation of new
rows:

``` r
library(latter)

penguins <- na.omit(palmerpenguins::penguins)
penguins$year <- NULL

set.seed(1)
train_rows <- sample(nrow(penguins), 250)
penguins_train <- penguins[train_rows, ]
penguins_test <- penguins[-train_rows, ]

extractor <- fit_extractor(
  penguins_train,
  method = scarf(encoder_hidden_dim = 16),
  exclude_columns = "species",
  epochs = 20,
  seed = 1
)
#> Epoch 1/20
#> Train metrics: Loss: 6.1522
#> Epoch 2/20
#> Train metrics: Loss: 6.0867
#> Epoch 3/20
#> Train metrics: Loss: 6.1047
#> Epoch 4/20
#> Train metrics: Loss: 6.0691
#> Epoch 5/20
#> Train metrics: Loss: 6.0366
#> Epoch 6/20
#> Train metrics: Loss: 6.0389
#> Epoch 7/20
#> Train metrics: Loss: 6.0497
#> Epoch 8/20
#> Train metrics: Loss: 5.9659
#> Epoch 9/20
#> Train metrics: Loss: 6.013
#> Epoch 10/20
#> Train metrics: Loss: 5.9962
#> Epoch 11/20
#> Train metrics: Loss: 5.9915
#> Epoch 12/20
#> Train metrics: Loss: 5.9592
#> Epoch 13/20
#> Train metrics: Loss: 5.9633
#> Epoch 14/20
#> Train metrics: Loss: 5.9907
#> Epoch 15/20
#> Train metrics: Loss: 5.9602
#> Epoch 16/20
#> Train metrics: Loss: 5.9514
#> Epoch 17/20
#> Train metrics: Loss: 5.9213
#> Epoch 18/20
#> Train metrics: Loss: 5.9483
#> Epoch 19/20
#> Train metrics: Loss: 5.9261
#> Epoch 20/20
#> Train metrics: Loss: 5.9328
extractor
#> <latter_extractor> SCARF
#>   Input columns:     6 (island, bill_length_mm, bill_depth_mm, flipper_length_mm, body_mass_g, ... (1 more))
#>   Latent dimension:  16
#>   Training:          250 rows, 20 epochs, batch size 256
#>   Preprocessing:     recipe

latent <- predict(extractor, penguins_test)
latent[1:3, 1:4]
#> # A tibble: 3 × 4
#>   extracted_dim_1 extracted_dim_2 extracted_dim_3 extracted_dim_4
#>             <dbl>           <dbl>           <dbl>           <dbl>
#> 1           0.345        -0.469             0.291           0.205
#> 2           0.355        -0.405             0.445           0.319
#> 3           0.198        -0.00534           0.232           0.960
```

An extractor can also be trained inside a `recipes` pipeline with
`step_extract_latent()`. It is trained in `prep()` and applied in
`bake()`, where it replaces the predictors with their latent
representation.

``` r
library(recipes)

rec <- recipe(species ~ ., data = penguins_train) |>
  step_normalize(all_numeric_predictors()) |>
  step_extract_latent(
    all_predictors(),
    method = binning(),
    epochs = 20,
    seed = 1
  )

rec_prepped <- prep(rec)
bake(rec_prepped, new_data = penguins_test) |> dim()
#> [1]  83 257
```

Extractors can be saved with `save_extractor()` and loaded with
`load_extractor()`. A prepared recipe can be saved with `saveRDS()`.

## Learn more

The vignette *Getting started with latter* covers the full workflow:
choosing and configuring a method, missing values, saving extractors, a
complete `tidymodels` workflow and the specifics of SubTab.

``` r
vignette("get-started", package = "latter")
```

## References

- **SCARF:** Bahri, D., Jiang, H., Tay, Y. and Metzler, D. (2022).
  SCARF: Self-supervised contrastive learning using random feature
  corruption. International Conference on Learning Representations
  (ICLR). <https://arxiv.org/abs/2106.15147>

- **VIME:** Yoon, J., Zhang, Y., Jordon, J. and van der Schaar, M.
  (2020). VIME: Extending the success of self- and semi-supervised
  learning to tabular domain. Advances in Neural Information Processing
  Systems (NeurIPS).

- **Binning:** Lee, K., Sim, Y.S., Cho, H.S., Eo, M., Yoon, S., Yoon, S.
  and Lim, W. (2024). Binning as a pretext task: Improving
  self-supervised learning in tabular domains. International Conference
  on Machine Learning (ICML). <https://arxiv.org/abs/2405.07414>

- **SubTab:** Ucar, T., Hajiramezanali, E. and Edwards, L. (2021).
  SubTab: Subsetting features of tabular data for self-supervised
  representation learning. Advances in Neural Information Processing
  Systems (NeurIPS). <https://arxiv.org/abs/2110.04361>
