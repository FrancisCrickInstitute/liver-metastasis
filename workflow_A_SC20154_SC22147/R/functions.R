## R/functions.R — helper functions used by the workflow A steps and figures
## (DGE with glmGamPoi, hypergeometric enrichment, volcano/MA/enrichment plots).
suppressPackageStartupMessages({
  library(ggplot2); library(ggrepel); library(dplyr); library(readr)
})

## ---------------------------------------------------------------------------
## DGE: single-cell glmGamPoi test, as run
## ---------------------------------------------------------------------------
## cells: data.frame(cellID, group) for the two groups; group1 is the numerator.
## NOTE (as run): every cell gets its own pseudobulk label (paste0(group, "_", 1:n)), so
##   pseudobulk_by does not aggregate anything -> this is a cell-level glmGamPoi test, NOT a
##   sample-level pseudobulk as implied by "n = 2 experiments" in the legends.
## NOTE (as run): Seurat-4-era panels (Fig 4E/4F, Supp 7C) used glmGamPoi 1.2.0, which had no
##   log-fold-change cap; V5 panels (Fig 4D, Supp 4L) used glmGamPoi 1.12.2 with max_lfc = 10.
run_glmgampoi_dge <- function(counts, cells, group1, group2, max_lfc = 10,
                              pseudobulk_by_cell = TRUE) {
  m <- as.matrix(counts[, cells$cellID, drop = FALSE])
  m <- m[rowSums(m) != 0, , drop = FALSE]
  group <- cells$group
  fit <- glmGamPoi::glm_gp(m, design = group)
  contrast <- paste0(group1, " - ", group2)
  args <- list(fit = fit, contrast = contrast, sort_by = "pval", decreasing = FALSE)
  if (pseudobulk_by_cell) {
    lab <- ave(group, group, FUN = function(g) paste0(g, "_", seq_along(g)))
    args$pseudobulk_by <- lab        # deprecated argument in newer glmGamPoi; kept to mirror the run
  }
  args$max_lfc <- max_lfc
  res <- tryCatch(do.call(glmGamPoi::test_de, args), error = function(e) {
    # pseudobulk_by with one label per cell is a no-op; drop it if this glmGamPoi version rejects it
    message("test_de without pseudobulk_by: ", conditionMessage(e)); args$pseudobulk_by <- NULL
    do.call(glmGamPoi::test_de, args)
  })
  res <- res[res$lfc > -100 & res$lfc < 100, ]
  res$padj <- res$adj_pval
  res$padj[res$padj == 0] <- min(res$padj[res$padj != 0])
  res$lg10p <- -log10(res$padj)
  data.frame(gene = res$name, logFC = res$lfc, padj = res$padj, lg10p = res$lg10p,
             stringsAsFactors = FALSE)
}

## MA-plot x value ("log10 Avg Intensity"): as run, AggregateExpression over ALL cells of the
## object (cluster_sample != "" is true for every cell), with cell 1 relabelled "Added" (Seurat-5 workaround).
## NOTE (as run): the A-value is a whole-dataset average, not the average of the compared cells.
ma_avg_intensity <- function(obj) {
  obj$DGE_sel <- "P1"; obj$DGE_sel[1] <- "Added"
  agg <- Seurat::AggregateExpression(obj, assays = "RNA", group.by = "DGE_sel", return.seurat = TRUE)
  x <- SeuratObject::LayerData(agg, assay = "RNA", layer = "data")
  data.frame(gene = rownames(x), avg_intensity = as.numeric(x[, grep("P1", colnames(x))]))
}

## ---------------------------------------------------------------------------
## DEG status rules (differ between pipeline generations)
## ---------------------------------------------------------------------------
deg_status <- function(logFC, padj, rule = c("2SD", "gt0")) {
  rule <- match.arg(rule)
  thr <- if (rule == "2SD") 2 * sd(logFC) else 0
  ifelse(logFC >  thr & padj < 0.05, "Up",
  ifelse(logFC < -thr & padj < 0.05, "Down", "Unchanged"))
}

## ---------------------------------------------------------------------------
## Gene sets
## "gmt2017" (as run): MSigDB h.all v6.1, c5.mf v5.2, c2.cp v5.2 (1329 sets) from the Crick reference
##   copy, human symbols mapped to mouse with the Ensembl release-89 HGNC->MGI table. This mirrors the
##   MSigDB hallmark, GO molecular function and c2 canonical pathway (1329 sets) collections used at the time.
## "msigdbr": current MSigDB via msigdbr (membership and GO names differ -> approximate).
## ---------------------------------------------------------------------------
read_gmt <- function(file) {
  l <- strsplit(readLines(file), "\t")
  data.frame(term = rep(vapply(l, `[`, "", 1), lengths(l) - 2),
             gene = unlist(lapply(l, function(x) x[-(1:2)])))
}
get_gene_sets <- function(source = GENESET_SOURCE) {
  if (source == "gmt2017") {
    gt <- read.delim(GENE_TABLE_R89, stringsAsFactors = FALSE)[, c("mgi_symbol", "hgnc_symbol")]
    gt <- unique(gt[gt$hgnc_symbol != "" & !is.na(gt$hgnc_symbol), ])
    to_mouse <- function(f) {
      x <- merge(read_gmt(file.path(MSIGDB_GMT_DIR, f)), gt, by.x = "gene", by.y = "hgnc_symbol")
      unique(data.frame(term = x$term, gene = x$mgi_symbol))   # unmapped human genes are dropped
    }
    return(list(h_hallmark = to_mouse("h.all.v6.1.symbols.gmt"),
                GO_MF      = to_mouse("c5.mf.v5.2.symbols.gmt"),
                Pathways   = to_mouse("c2.cp.v5.2.symbols.gmt")))
  }
  ms <- function(...) msigdbr::msigdbr(db_species = "HS", species = "Mus musculus", ...)
  cp <- dplyr::bind_rows(lapply(c("CP:BIOCARTA", "CP:KEGG_LEGACY", "CP:PID", "CP:REACTOME"),
                                function(s) ms(collection = "C2", subcollection = s)))
  to_t2g <- function(x) unique(data.frame(term = x$gs_name, gene = x$gene_symbol))
  list(h_hallmark = to_t2g(ms(collection = "H")),
       GO_MF      = to_t2g(ms(collection = "C5", subcollection = "GO:MF")),
       Pathways   = to_t2g(cp))
}

## Two-sided hypergeometric enrichment, as run
## up-gene terms are plotted positive (-log10 FDR), down-gene terms negative; top 10 per direction.
## clusterProfiler::enricher defaults kept as run: pvalueCutoff = 0.5, qvalueCutoff = 0.2,
## minGSSize = 10, maxGSSize = 500, BH; universe = all genes in each collection.
run_two_sided_enrichment <- function(up, down, gene_sets, top_n = 10, pvalueCutoff = 0.5) {
  one <- function(genes, sign) {
    if (length(genes) < 3) return(NULL)
    out <- lapply(names(gene_sets), function(cl) {
      e <- clusterProfiler::enricher(genes, TERM2GENE = gene_sets[[cl]], pvalueCutoff = pvalueCutoff)
      if (is.null(e)) return(NULL)
      e <- as.data.frame(e); if (!nrow(e)) return(NULL)
      e$Collection <- cl; e
    })
    out <- dplyr::bind_rows(out); if (!nrow(out)) return(NULL)
    out$log10FDR <- sign * -log10(out$p.adjust)
    out <- out[order(-abs(out$log10FDR)), ]
    out$rank_in_direction <- seq_len(nrow(out)); out
  }
  all <- dplyr::bind_rows(one(up, +1), one(down, -1))
  list(all = all, top = all[all$rank_in_direction <= top_n, ])
}

## ---------------------------------------------------------------------------
## Plots (ggplot2) — styling as in the original figures
## ---------------------------------------------------------------------------
.theme_report <- function() {
  theme_bw() + theme(
    axis.text = element_text(size = 8), axis.title = element_text(size = 8),
    axis.line = element_line(colour = "black"),
    panel.border = element_rect(colour = "black", fill = NA, linewidth = 1),
    plot.title = element_text(hjust = 0.5, size = 12))
}
.status_cols <- c(Up = "red", Down = "blue", Unchanged = "black")

## Labels: top and bottom 20 genes by X*Y (as run)
.label_top <- function(df, w, n = 20) {
  o <- order(w); sel <- unique(c(head(df$gene[o], n), tail(df$gene[o], n)))
  ifelse(df$gene %in% sel, df$gene, "")
}

plot_volcano <- function(df, title, status_rule = "gt0", line_sd = 1, seed = 42) {
  df$DGE_Status <- deg_status(df$logFC, df$padj, status_rule)
  df$label <- .label_top(df, df$logFC * df$lg10p)
  s <- line_sd * sd(df$logFC)
  set.seed(seed)
  ggplot(df, aes(logFC, lg10p, colour = DGE_Status, label = label)) +
    geom_vline(xintercept = c(s, -s), colour = "darkgrey", linetype = 2) +
    geom_vline(xintercept = 0, colour = "darkgrey") + geom_hline(yintercept = 0, colour = "darkgrey") +
    geom_point(shape = 16, size = 1, alpha = 0.7) +
    geom_text_repel(size = 3, max.iter = 10000, show.legend = FALSE, max.overlaps = Inf) +
    scale_colour_manual("DGE Status", values = .status_cols) +
    scale_y_continuous(breaks = seq(0, 400, 50)) + scale_x_continuous(breaks = seq(-400, 400, 2)) +
    labs(title = paste0("Volcano Plot for DGE Comparison ", title),
         x = paste0("log2-Fold Change ", title), y = paste0("-log10(adj p-value) ", title)) +
    .theme_report() + guides(colour = guide_legend(override.aes = list(size = 5)))
}

plot_ma <- function(df, title, status_rule = "2SD", line_sd = 2, seed = 42, highlight = NULL) {
  df$DGE_Status <- deg_status(df$logFC, df$padj, status_rule)
  df$label <- .label_top(df, df$avg_intensity * df$logFC)
  df$label[df$gene %in% highlight] <- ""           # highlighted genes are labelled separately below
  s <- line_sd * sd(df$logFC)
  set.seed(seed)
  p <- ggplot(df, aes(avg_intensity, logFC, colour = DGE_Status, label = label)) +
    geom_hline(yintercept = c(s, -s), colour = "darkgrey", linetype = 2) +
    geom_point(shape = 16, size = 1, alpha = 0.7) +
    geom_text_repel(size = 3, max.iter = 10000, show.legend = FALSE, max.overlaps = Inf) +
    scale_colour_manual("DGE Status", values = .status_cols) +
    scale_y_continuous(breaks = seq(-20, 20, 2)) +
    labs(title = paste0("MA-stype Plot for DGE Comparison ", title),
         x = paste0("log10 Avg Intensity ", title), y = paste0("log2-Fold Change ", title)) +
    .theme_report() + guides(colour = guide_legend(override.aes = list(size = 5)))
  if (!is.null(highlight)) {
    ## NOTE (as run): the published S100a9 emphasis was added by hand after export; reproduced here as larger text.
    h <- df[df$gene %in% highlight, ]
    p <- p + geom_text_repel(data = h, aes(label = gene), size = 5, fontface = "bold",
                             show.legend = FALSE, colour = "red")
  }
  p
}

## Enrichment bar chart (ggplot: coord_flip, fill = Collection, dashed |log10 0.05|)
## NOTE (as run): term IDs longer than 30 characters are split at 30 and truncated at 60 characters.
enrichment_barplot <- function(top, title,
                               cols = c(GO_MF = "#F8766D", Pathways = "#00BA38", h_hallmark = "#619CFF")) {
  top$log10FDR <- round(top$log10FDR, 2)
  top <- top[order(top$log10FDR), ]
  top$ID <- ifelse(nchar(top$ID) > 30,
                   paste0(substr(top$ID, 1, 30), " \n ", substr(top$ID, 31, 60)), top$ID)
  top$ID <- factor(top$ID, levels = unique(top$ID))
  ggplot(top, aes(ID, log10FDR, fill = Collection)) +
    geom_bar(stat = "identity", colour = "black") + coord_flip() +
    scale_fill_manual(values = cols, limits = names(cols)) +   # legend order/entries as in the report figures
    geom_hline(yintercept = c(-log10(0.05), log10(0.05)), colour = "grey", linewidth = 0.5, linetype = 2) +
    geom_hline(yintercept = 0, colour = "black", linewidth = 0.5) +
    labs(title = title, y = "-log10(FDR)", x = "") + .theme_report()
}

save_pdf <- function(p, file, width = 7, height = 7) {
  dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
  ggsave(file, plot = p, width = width, height = height, device = grDevices::pdf)
  message("written: ", file)
}
