testthat::test_that("QR works", {
    path1 <- testthat::test_path("data", "demetra_m1.csv")
    extract_QR(file = path1) |>
        expect_message()

    path2 <- testthat::test_path("data", "demetra_m2.csv")
    extract_QR(file = path2) |>
        expect_message() |>
        expect_warning(regexp = "arima\\.p")

    path3 <- testthat::test_path("data", "demetra_m3.csv")
    qr3 <- extract_QR(file = path3)
})

testthat::test_that("extract_QR warns when series are invalid or empty", {
    path3 <- testthat::test_path("data", "demetra_m3.csv")
    lines <- readLines(path3)
    header <- lines[1L]
    n_semi <- length(gregexpr(";", header, fixed = TRUE)[[1L]])
    empty_row <- paste0("Invalid_Series", strrep(";", n_semi))

    all_invalid_csv <- tempfile(fileext = ".csv")
    on.exit(unlink(all_invalid_csv), add = TRUE)
    writeLines(c(header, empty_row), all_invalid_csv)

    expect_warning(
        extract_QR(file = all_invalid_csv),
        regexp = "invalid or empty.*Invalid_Series"
    )
    qr_all_invalid <- suppressWarnings(extract_QR(file = all_invalid_csv))
    expect_s3_class(qr_all_invalid, "QR_matrix")
    expect_identical(nrow(qr_all_invalid[["modalities"]]), 1L)
    expect_true(all(is.na(qr_all_invalid[["modalities"]][, -1L])))

    mixed_csv <- tempfile(fileext = ".csv")
    on.exit(unlink(mixed_csv), add = TRUE)
    writeLines(c(header, empty_row, lines[2L]), mixed_csv)

    expect_warning(
        suppressMessages(extract_QR(file = mixed_csv)),
        regexp = "Some series.*invalid or empty.*Invalid_Series"
    )
    qr_mixed <- suppressWarnings(
        suppressMessages(extract_QR(file = mixed_csv))
    )
    expect_s3_class(qr_mixed, "QR_matrix")
    expect_identical(nrow(qr_mixed[["modalities"]]), 2L)
    expect_true(all(is.na(qr_mixed[["modalities"]][1L, -1L])))
    expect_false(all(is.na(qr_mixed[["modalities"]][2L, -1L])))

    df_invalid <- data.frame(
        X = c("Invalid_Quality", "Valid_Series"),
        quality.summary = c("Invalid", "Good"),
        span.start = c("2000-01-01", "2000-01-01"),
        span.end = c("2024-12-01", "2024-12-01"),
        span.n = c(300L, 300L),
        stringsAsFactors = FALSE
    )
    extract_QR(x = df_invalid) |>
        expect_warning(regexp = "Some items are missing") |>
        expect_warning(
            regexp = "Some series.*invalid or empty.*Invalid_Quality"
        )
})
