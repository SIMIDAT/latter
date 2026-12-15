# Configuration of the self-supervised methods

# Each method have a constructor (scarf(), vime(), binning() and subtab()).
# The object only stores the hyperparameters of the pretext task and of the networks.
# The training is not implemented here.



#' INternal constructor
#'
#' Structure with class = "latter method"
#'
#' @param name Lower-case name of the method
#' @param label Name used in printed output
#' @param params Named list with the hyperparameters of the method
#'
#' @returns An object of class \code{c("latter_<name>", "latter_method")}.
#' @noRd
new_latter_method <- function(name, label, params) {
  return (
    structure(
      list(name = name, label = label, params = params),
      class = c(paste0("latter_", name), "latter_method")
    )
  )
}






# SCARF

#' SCARF configuration (Bahri et al., 2022)
#'
#' Hyperparameters of SCARF. Pass the result to the
#' \code{method} argument of \code{fit_extractor()} or \code{step_extract_latent()}.
#'
#' @param corruption_rate Fraction of the features of each row that are
#'   replaced by values drawn from their empirical marginal distribution.
#'   Default: \code{0.6}.
#' @param temperature Temperature of the contrastive loss. Default: \code{1}.
#' @param encoder_hidden_dim,encoder_layers Width and number of layers of the
#'   encoder. Default: \code{256} and \code{4}.
#' @param head_hidden_dim,head_layers Width and number of layers of the
#'   pretraining (projection) head. Default: \code{256} and \code{2}.
#' @param dropout Dropout probability in the encoder and head. Default: \code{0}.
#' @param learning_rate Learning rate of Adam. Default: \code{0.001}.
#'
#'
#' @details
#' The encoder \eqn{f} and the pretraining head \eqn{g} are ReLU networks
#' (linear layers, ReLU and optional dropout). The loss is the InfoNCE of
#' Algorithm 1 in Bahri et al. (2022)
#'
#' @section Differences from the original:
#' \itemize{
#'   \item The corrupted values are taken from a random row of the same batch,
#'     not from the whole training set. Each feature is corrupted
#'     independently with probability \code{corruption_rate}, instead of
#'     corrupting exactly \eqn{\lfloor c M \rfloor} features per row. The
#'     paper reports that this variant performs roughly the same.
#'   \item Categorical features enter the encoder through learned embeddings
#'     instead of one-hot vectors. They are corrupted before the embedding, as
#'     in the paper.
#'   \item There is no early stopping: the number of epochs is fixed.
#' }
#'
#' @references Bahri, D., Jiang, H., Tay, Y. and Metzler, D. (2022). SCARF:
#'   Self-supervised contrastive learning using random feature corruption.
#'   \emph{International Conference on Learning Representations}.
#'
#' @returns An object of class \code{latter_scarf}.
#'
#'
#' @examples
#' scarf()
#' scarf(corruption_rate = 0.4, temperature = 0.5)
#' @export
scarf <- function(corruption_rate = 0.6,
                  temperature = 1,
                  encoder_hidden_dim = 256,
                  encoder_layers = 4,
                  head_hidden_dim = 256,
                  head_layers = 2,
                  dropout = 0,
                  learning_rate = 1e-3) {

  check_number(corruption_rate, "corruption_rate", min = 0, max = 1)
  check_number(temperature, "temperature", min = 0, min_inclusive = FALSE)
  check_number(dropout, "dropout", min = 0, max = 1, max_inclusive = FALSE)
  check_number(learning_rate, "learning_rate", min = 0, min_inclusive = FALSE)

  new_latter_method("scarf", "SCARF", list(
    corruption_rate = corruption_rate,
    temperature = temperature,
    encoder_hidden_dim = check_count(encoder_hidden_dim, "encoder_hidden_dim"),
    encoder_layers = check_count(encoder_layers, "encoder_layers"),
    head_hidden_dim = check_count(head_hidden_dim, "head_hidden_dim"),
    head_layers = check_count(head_layers, "head_layers"),
    dropout = dropout,
    learning_rate = learning_rate
  ))


}




# VIME

#' VIME configuration
#'
#' Hyperparameters of the self-supervised part of VIME (Yoon et al., 2020).
#'
#' @param corruption_rate Probability \eqn{p_m} of masking (corrupting) each
#'   feature. Default: \code{0.3}.
#' @param alpha Weight of the feature reconstruction loss relative to the mask
#'   estimation loss. Default: \code{2}.
#' @param hidden_dim Width of the layers of the encoder, which is also the size
#'   of the representation. \code{NULL} (default) uses the width of the input of
#'   the encoder: the number of numerical columns plus the size of the
#'   embeddings of the categorical ones.
#' @param layers Number of layers of the encoder (each one is a linear layer
#'   followed by ReLU). Default: \code{1}.
#' @param learning_rate Learning rate. Default: \code{0.001}
#'
#' @details
#' The encoder is trained to estimate the mask of corrupted features and to
#' reconstruct the original values. The defaults of \code{corruption_rate},
#' \code{alpha}, the encoder and the optimizer (RMSprop) are those of the
#' official code.
#'
#'
#'
#' @section Differences from the original:
#'
#' \itemize{
#'   \item The corruption is drawn again for every batch, with values taken from
#'     a random row of the same batch. The official code corrupts the whole
#'     training set once, before training.
#'   \item Categorical features enter the encoder through learned embeddings.
#'   \item The numerical features are not passed through a sigmoid in the
#'     reconstruction, because latter standardizes them instead of scaling them
#'     to [0, 1].
#' }
#'
#' @references Yoon, J., Zhang, Y., Jordon, J. and van der Schaar, M. (2020).
#'   VIME: Extending the success of self- and semi-supervised learning to
#'   tabular domain. \emph{Advances in Neural Information Processing Systems},
#'   33.
#'
#' @returns An object of class \code{latter_vime}.
#'
#'
#' @examples
#' vime()
#' vime(corruption_rate = 0.5, alpha = 1)
#' @export
vime <- function(corruption_rate = 0.3,
                 alpha = 2,
                 hidden_dim = NULL,
                 layers = 1,
                 learning_rate = 1e-3) {

  check_number(corruption_rate, "corruption_rate", min = 0, max = 1)
  check_number(alpha, "alpha", min = 0)
  check_number(learning_rate, "learning_rate", min = 0, min_inclusive = FALSE)
  check_count(layers, "layers")

  new_latter_method("vime", "VIME", list(
    corruption_rate = corruption_rate,
    alpha = alpha,
    hidden_dim = if (is.null(hidden_dim)) NULL else check_count(hidden_dim, "hidden_dim"),
    layers = layers,
    learning_rate = learning_rate
  ))
}



# BINNING

#' Binning configuration
#'
#' Hyperparameters of "Binning as a pretext task" (Lee et al., 2024).
#'
#' @param n_bins Maximum number of bins \eqn{T} per feature. Default: \code{10}.
#' @param objective Pretext objective. Only \code{"xent"} (BinXent: one
#'   classification per feature) is available for now.
#' @param handle_categorical How categorical features with more levels than
#'   \code{n_bins} are binned. Only \code{"top_frequent"}.
#' @param corruption If \code{TRUE}, features are corrupted with values of other
#'   rows before encoding. Default: \code{FALSE}
#' @param corruption_rate Fraction of corrupted features when \code{corruption = TRUE}. Default \code{0.2}.
#' @param encoder_hidden_dim Width of the encoder. Default \code{256}.
#' @param encoder_layers Number of layers of the encoder. Default: \code{2}.
#' @param decoder_layers Number of layers of the decoder. Default: \code{2}.
#' @param learning_rate Learning rate. Default: \code{1e-4}.
#'
#'
#' @details
#' The encoder is trained to predict, for every feature, the quantile bin of
#' its value (BinXent).
#'
#'
#' @section Differences from the original:
#' \itemize{
#'   \item Every feature gets \code{n_bins} bins of equal frequency. The
#'     official code builds one bin fewer, whose last bin holds twice the rows.
#'   \item Categorical features are recognized by their type (\code{factor} or
#'     \code{character}) and enter the encoder through learned embeddings. The
#'     paper treats as categorical the columns with fewer than 20 distinct
#'     values and passes their codes to the network as numbers.
#'   \item Only BinXent is available. The official default, BinRecon, is not
#'     implemented yet.
#'   \item The encoder has no dropout and the weight decay also applies to the
#'     biases.
#' }
#'
#' @references Lee, K.-Y., Kim, Y., Lee, S. and Kim, S. (2024). Binning as a
#'   pretext task: Improving self-supervised learning in tabular domains.
#'   \emph{International Conference on Machine Learning}.
#'
#' @returns An object of class \code{latter_binning}.
#'
#'
#' @examples
#' binning()
#' binning(n_bins = 20, corruption = TRUE)
#' @export
binning <- function(n_bins = 10,
                    objective = "xent",  # Only implemented for now
                    handle_categorical = "top_frequent",
                    corruption = FALSE,
                    corruption_rate = 0.2,
                    encoder_hidden_dim = 256,
                    encoder_layers = 2,
                    decoder_layers = 2,
                    learning_rate = 1e-4) {

  check_choice(objective, "objective", "xent")
  check_choice(handle_categorical, "handle_categorical", "top_frequent")
  check_flag(corruption, "corruption")
  check_number(corruption_rate, "corruption_rate", min = 0, max = 1)
  check_number(learning_rate, "learning_rate", min = 0, min_inclusive = FALSE)

  new_latter_method("binning", "Binning", list(
    n_bins = check_count(n_bins, "n_bins", min = 2),
    objective = objective,
    handle_categorical = handle_categorical,
    corruption = corruption,
    corruption_rate = corruption_rate,
    encoder_hidden_dim = check_count(encoder_hidden_dim, "encoder_hidden_dim"),
    encoder_layers = check_count(encoder_layers, "encoder_layers"),
    decoder_layers = check_count(decoder_layers, "decoder_layers"),
    learning_rate = learning_rate
  ))
}



# SUBTAB

#' SubTab configuration
#'
#' Hyperparameters of SubTab (Ucar et al., 2021). SubTab only works with
#' numerical columns: categorical variables must be one-hot encoded first.
#'
#' @param n_views Number of subsets (views) of columns. Default: \code{4}.
#' @param overlap Fraction of the base width shared by neighbouring views,
#'   in [0, 1). Default: \code{0.75}.
#' @param shuffle_columns If \code{TRUE}, columns are permuted once before
#'   splitting them into views. Default: \code{FALSE}.
#' @param contrastive_loss,distance_loss Add the contrastive and the distance
#'   losses to the reconstruction loss. Default: both \code{TRUE}.
#' @param temperature Temperature of the contrastive loss. Default: \code{0.1}.
#' @param noise_type One of \code{"swap_noise"}, \code{"gaussian_noise"},
#'   \code{"zero_out"}, or \code{"none"} to add no noise. Default: \code{"swap_noise"}.
#' @param masking_ratio Probability of adding noise to each value. Default: \code{0.3}.
#' @param noise_level Standard deviation of the Gaussian noise. Default: \code{0.1}.
#' @param noise_on_binary If \code{FALSE} (latter's default), binary columns
#'   (i.e. one-hot dummies) never receive noise. The official code corrupts
#'   every column (\code{TRUE}). Default: \code{TRUE}.
#' @param hidden_dims Widths of the encoder layers. Official: \code{c(784, 784)}
#'   for MNIST; latter uses \code{c(256, 256)}.
#' @param shallow If \code{TRUE}, the encoder has a single hidden layer, as in
#'   the official default. Default: \code{TRUE}.
#' @param dropout Dropout probability. Default: \code{0}.
#' @param learning_rate Learning rate of Adamw. Default: \code{0.001}.
#'
#' @details
#' The columns are split into \code{n_views} overlapping subsets. A shared
#' encoder reconstructs the whole row from each subset; the contrastive and
#' distance losses compare the projections of the subsets. The representation
#' of a row is the mean of the representations of its subsets. The defaults of the views, the
#' noise and the losses are those of the official configuration for MNIST
#'
#' @section Differences from the original:
#' \itemize{
#'   \item The noise is only added during training. The official code also adds
#'     it when it extracts the representations for evaluation.
#'   \item The default \code{masking_ratio} is that of \code{mnist.yaml}
#'     (0.3); Table A1 reports 0.15 for MNIST and 0.2 for the tabular datasets.
#' }
#'
#' @references Ucar, T., Hajiramezanali, E. and Edwards, L. (2021). SubTab:
#'   Subsetting features of tabular data for self-supervised representation
#'   learning. \emph{Advances in Neural Information Processing Systems}, 34.
#'
#' @returns An object of class \code{latter_subtab}.
#'
#'
#' @examples
#' subtab()
#' subtab(n_views = 3, overlap = 0.5, noise_type = "gaussian_noise")
#' @export
subtab <- function(n_views = 4,
                   overlap = 0.75,
                   shuffle_columns = FALSE,
                   contrastive_loss = TRUE,
                   distance_loss = TRUE,
                   temperature = 0.1,
                   noise_type = c("swap_noise", "gaussian_noise", "zero_out", "none"),
                   masking_ratio = 0.3,
                   noise_level = 0.1,
                   noise_on_binary = TRUE,
                   hidden_dims = c(256, 256),
                   shallow = TRUE,
                   dropout = 0,
                   learning_rate = 1e-3) {

  n_views <- check_count(n_views, "n_views")
  check_number(overlap, "overlap", min = 0, max = 1, max_inclusive = FALSE)
  check_flag(shuffle_columns, "shuffle_columns")
  check_flag(contrastive_loss, "contrastive_loss")
  check_flag(distance_loss, "distance_loss")
  check_number(temperature, "temperature", min = 0, min_inclusive = FALSE)
  noise_type <- noise_type[1]  # The default is the vector of choices: take the first one
  check_choice(noise_type, "noise_type", c("swap_noise", "gaussian_noise", "zero_out", "none"))
  check_number(masking_ratio, "masking_ratio", min = 0, max = 1)
  check_number(noise_level, "noise_level", min = 0)
  check_flag(noise_on_binary, "noise_on_binary")
  check_flag(shallow, "shallow")
  check_number(dropout, "dropout", min = 0, max = 1, max_inclusive = FALSE)
  check_number(learning_rate, "learning_rate", min = 0, min_inclusive = FALSE)

  if (n_views < 2 && (contrastive_loss || distance_loss)) {
    stop("The contrastive and distance losses need 'n_views' >= 2. ",
         "Increase 'n_views' or set both losses to FALSE.", call. = FALSE)
  }

  new_latter_method("subtab", "SubTab", list(
    n_views = n_views,
    overlap = overlap,
    shuffle_columns = shuffle_columns,
    contrastive_loss = contrastive_loss,
    distance_loss = distance_loss,
    temperature = temperature,
    noise_type = noise_type,
    masking_ratio = masking_ratio,
    noise_level = noise_level,
    noise_on_binary = noise_on_binary,
    hidden_dims = check_counts(hidden_dims, "hidden_dims"),
    shallow = shallow,
    dropout = dropout,
    learning_rate = learning_rate
  ))
}


# Print method for the objects with class = latter_method

#' @export
print.latter_method <- function(x, ...) {
  cat("<latter method: ", x$label, ">\n", sep = "")

  values <- vapply(x$params, function(v) if (is.null(v)) "NULL" else paste(format(v), collapse = ", "), character(1))
  width <- max(nchar(names(values)))

  for (i in seq_along(values)) {
    cat("  ", formatC(names(values)[i], width = -width), "  ", values[[i]], "\n", sep = "")
  }

  invisible(x)
}


# From a name or an object to a method object

#' Convert the 'method' argument into a method object
#'
#' Users can pass a method object (\code{scarf(...)}) or just its name
#' (\code{"scarf"}, \code{"SCARF"}, \code{"SubTab"}...). A name gives the
#' method with its default hyperparameters.
#'
#' @param method A \code{latter_method} object or a single character string.
#'
#' @returns A \code{latter_method} object.
#' @noRd
as_latter_method <- function(method) {

  # If it is already a "latter_method", return the same object and end.
  if (inherits(method, "latter_method")) {
    return(method)
  }

  # Else, checks and create the object
  constructors <- list(scarf = scarf, vime = vime, binning = binning, subtab = subtab)

  if (!is.character(method) || length(method) != 1 || is.na(method)) {
    stop("'method' must be a method object, e.g. scarf(), or one of: ",
         paste0("\"", names(constructors), "\"", collapse = ", "), ".", call. = FALSE)
  }

  key <- tolower(method)
  if (!key %in% names(constructors)) {
    stop("Unknown method \"", method, "\". Available: ",
         paste0("\"", names(constructors), "\"", collapse = ", "), ".", call. = FALSE)
  }

  return (constructors[[key]]())
}
