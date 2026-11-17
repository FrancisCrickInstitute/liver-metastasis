## =============================================================================
## Helper functions used by the workflow B steps and figures
## =============================================================================
suppressPackageStartupMessages({
  library(Seurat); library(SeuratObject); library(ggplot2); library(dplyr)
})

## Design tables: leading "# ..." lines are provenance comments. Hex colours also start with "#",
## so comment.char cannot be used.
read_design <- function(file) {
  txt <- grep("^#", readLines(file), value = TRUE, invert = TRUE)
  utils::read.delim(text = txt, sep = "\t", stringsAsFactors = FALSE, check.names = FALSE,
                    comment.char = "", colClasses = "character")
}

## Show a plot only inside a knitr/quarto render (Rscript on a headless node has no screen device)
show_plot <- function(p) if (isTRUE(getOption("knitr.in.progress"))) print(p)

save_pdf <- function(plot, name, width = 7, height = 7) {
  fn <- file.path(OUT_DIR, name)
  grDevices::pdf(fn, width = width, height = height); print(plot); grDevices::dev.off()
  message("written: ", fn); invisible(fn)
}

## Plot theme of the original figures (theme_bw + black border)
theme_report <- function() {
  theme_bw() + theme(
    axis.text  = element_text(size = 8), axis.title = element_text(size = 8),
    axis.line  = element_line(colour = "black"),
    panel.border = element_rect(colour = "black", fill = NA, linewidth = 1),
    plot.title = element_text(hjust = 0.5, size = 12))
}

## Cell-cycle genes. NOTE (as run): the original pulled the gene lists from an internal database
## ag_lab_categories__41 (S) / __42 (G2M) = mouse symbols of the Tirosh et al. 2015 lists.
## Explicit replacement: Seurat's human lists converted to mouse symbol case.
mouse_cc_genes <- function() {
  to_mouse <- function(x) paste0(substr(x, 1, 1), tolower(substring(x, 2)))
  list(s   = to_mouse(Seurat::cc.genes.updated.2019$s.genes),
       g2m = to_mouse(Seurat::cc.genes.updated.2019$g2m.genes))
}

## Load the saved S4 results object without its defining package: slots are read as attributes.
read_saved_dge_table <- function(file = SAVED_OBIO_560) {
  e <- new.env(); nm <- suppressWarnings(load(file, envir = e))
  attr(e[[nm[1]]], "dataTableList")$DGE_table
}

## Extract one comparison from the saved wide DGE table
saved_dge <- function(dge_name, dge_table = read_saved_dge_table()) {
  pick <- function(p) dge_table[[grep(paste0("^contrast_[0-9]+_", p, "_", dge_name, "$"), names(dge_table))]]
  data.frame(gene = dge_table$gene, logFC = pick("logFC"), padj = pick("padj"), lg10p = pick("lg10p"),
             A = dge_table[[paste0("add_MA_cts_MA_Avg_", dge_name)]])
}

## glmGamPoi DGE AS RUN
dge_glmgampoi <- function(obj, groupA, groupB, group_col = "sampleName") {
  md    <- obj@meta.data
  cells <- rownames(md)[md[[group_col]] %in% c(groupA, groupB)]
  counts <- SeuratObject::LayerData(obj, assay = "RNA", layer = "counts")[, cells]
  counts <- counts[Matrix::rowSums(counts) != 0, ]
  group  <- md[cells, group_col]
  fit <- glmGamPoi::glm_gp(as.matrix(counts), design = group)
  contr <- str2lang(sprintf("%s - %s", groupA, groupB))
  # NOTE (as run): test_de(..., pseudobulk_by = <one unique label per cell>) i.e. NO aggregation:
  # cells are the replicates (one CellRanger sample per condition). Equivalent call without pseudobulk:
  res <- eval(bquote(glmGamPoi::test_de(fit, contrast = .(contr), sort_by = pval, decreasing = FALSE)))
  res <- res[res$lfc > -100 & res$lfc < 100, ]          # lfc is capped at +/-10 by test_de(max_lfc = 10)
  res$padj <- res$adj_pval
  res$padj[res$padj == 0] <- min(res$padj[res$padj != 0])
  res$lg10p <- -log10(res$padj)
  ## MA x-axis: Seurat::AggregateExpression(return.seurat = TRUE) over ALL cells of both groups
  ## = log1p(CP10k of the summed counts) (natural log; labelled "log10 Avg Intensity" as run)
  allc <- SeuratObject::LayerData(obj, assay = "RNA", layer = "counts")[, cells]
  s <- Matrix::rowSums(allc)
  A <- data.frame(gene = names(s), A = log1p(s / sum(s) * 1e4))
  out <- merge(data.frame(gene = res$name, logFC = res$lfc, padj = res$padj, lg10p = res$lg10p), A,
               by = "gene", all = TRUE)
  out[is.na(out)] <- 0                                   # as run: untested genes -> 0
  out
}

dge_status <- function(df) {
  st <- rep("Unchanged", nrow(df))
  st[df$logFC > 0 & df$padj < 0.05 & df$padj > 0] <- "Up"
  st[df$logFC < 0 & df$padj < 0.05 & df$padj > 0] <- "Down"
  factor(st, levels = c("Up", "Down", "Unchanged"))
}

## MA plot AS RUN: dashed lines at +/- 1 SD of logFC; labels = top/bottom 20 by A*logFC
plot_ma <- function(df, title, status_labels = c(Up = "Up", Down = "Down", Unchanged = "Unchanged"),
                    highlight = NULL, n_label = 20) {
  df$DGE_Status <- dge_status(df)
  sdv <- stats::sd(df$logFC)
  w <- df$A * df$logFC
  lab <- c(df$gene[order(w, decreasing = TRUE)][1:n_label], df$gene[order(w)][1:n_label], highlight)
  df$label <- ifelse(df$gene %in% lab, df$gene, "")
  ggplot(df, aes(A, logFC, colour = DGE_Status, label = label)) +
    geom_hline(yintercept = c(sdv, -sdv), colour = "darkgrey", linetype = 2) +
    geom_point(shape = 16, size = 0.75, alpha = 0.7) +
    # default max.overlaps = 10 drops crowded labels, as in the original
    ggrepel::geom_text_repel(size = 3, max.iter = 10000, show.legend = FALSE) +
    scale_colour_manual("DGE Status", values = c(Up = "red", Down = "blue", Unchanged = "black"),
                        labels = status_labels) +
    scale_y_continuous(breaks = seq(-20, 20, 2)) +
    guides(colour = guide_legend(override.aes = list(shape = 16, size = 5))) +
    xlab("log10 Avg Intensity") + ylab("log2-Fold Change") + ggtitle(title) + theme_report()
}

## Volcano plot (companion to every MA plot)
plot_volcano <- function(df, title, n_label = 20) {
  df$DGE_Status <- dge_status(df)
  sdv <- stats::sd(df$logFC)
  w <- df$logFC * df$lg10p
  lab <- c(df$gene[order(w, decreasing = TRUE)][1:n_label], df$gene[order(w)][1:n_label])
  df$label <- ifelse(df$gene %in% lab, df$gene, "")
  ggplot(df, aes(logFC, lg10p, colour = DGE_Status, label = label)) +
    geom_vline(xintercept = c(sdv, -sdv), colour = "darkgrey", linetype = 2) +
    geom_hline(yintercept = 0, colour = "darkgrey") +
    geom_point(shape = 16, size = 0.75, alpha = 0.7) +
    # default max.overlaps = 10 drops crowded labels, as in the original
    ggrepel::geom_text_repel(size = 3, max.iter = 10000, show.legend = FALSE) +
    scale_colour_manual("DGE Status", values = c(Up = "red", Down = "blue", Unchanged = "black")) +
    xlab("log2-Fold Change") + ylab("-log10(adj p-value)") + ggtitle(title) + theme_report()
}

## Hypergeometric enrichment AS RUN: clusterProfiler::enricher, no explicit universe,
## pvalueCutoff 0.5, top 10 terms per direction; sign: + for genes UP in groupA, - for genes DOWN.
enrich_up_down <- function(dge, term2gene, collection = "h_hallmark", top_n = 10, p_cut = 0.5) {
  st <- dge_status(dge)
  run <- function(genes, sign) {
    if (length(genes) < 3) return(NULL)
    r <- as.data.frame(clusterProfiler::enricher(genes, TERM2GENE = term2gene, pvalueCutoff = p_cut))
    if (nrow(r) == 0) return(NULL)
    r$Collection <- collection
    r$log10FDR <- sign * -log10(r$p.adjust)
    r <- r[order(abs(r$log10FDR), decreasing = TRUE), ]
    list(all = r, top = utils::head(r, top_n))
  }
  # NOTE (as run): the original table labels these blocks with swapped 'direction' names; signs are as here.
  up <- run(dge$gene[st == "Up"],  +1)
  dn <- run(dge$gene[st == "Down"], -1)
  list(all = rbind(up$all, dn$all), top = rbind(up$top, dn$top))
}

## Hallmark gene sets for mouse. NOTE (as run): original = MSigDB hallmarks from an internal database
## (MSigDB H, mouse symbols, version not recorded). Replacement: msigdbr.
hallmark_term2gene <- function() {
  h <- tryCatch(msigdbr::msigdbr(species = "Mus musculus", collection = "H"),
                error = function(e) msigdbr::msigdbr(species = "Mus musculus", category = "H"))
  unique(data.frame(term = h$gs_name, gene = h$gene_symbol))
}

## Enrichment barplot AS RUN
plot_enrichment_bars <- function(top, title) {
  top <- top[order(top$log10FDR), ]
  top$ID <- ifelse(nchar(top$ID) > 30, paste0(substr(top$ID, 1, 30), " \n ", substr(top$ID, 31, 60)), top$ID)
  top$ID <- factor(top$ID, levels = unique(top$ID))
  ggplot(top, aes(ID, log10FDR, fill = Collection)) +
    geom_bar(stat = "identity", colour = "black") + coord_flip() +
    scale_fill_manual(values = c(h_hallmark = scales::hue_pal()(1))) +
    geom_hline(yintercept = c(-log10(0.05), log10(0.05)), colour = "grey", linewidth = 0.5, linetype = 2) +
    geom_hline(yintercept = 0, colour = "black", linewidth = 0.5) +
    labs(title = title, y = "-log10(FDR)", x = "") + theme_report()
}

## UMAP scatter AS RUN
plot_umap <- function(md, colour_col, colours = NULL, title = "") {
  md <- md[order(rownames(md)), ]   # as run: merge() by cellID sorts cells -> same over-plotting order
  lim <- function(v) c(1.1 * min(v), 1.1 * max(v))
  p <- ggplot(md, aes(UMAP_1, UMAP_2, colour = .data[[colour_col]])) +
    geom_point(shape = 16, size = 0.75) + xlab("UMAP1") + ylab("UMAP2") +
    xlim(lim(md$UMAP_1)) + ylim(lim(md$UMAP_2)) + coord_fixed(ratio = 1) +
    guides(colour = guide_legend(override.aes = list(shape = 16, size = 5))) +
    ggtitle(title) + theme_report() + theme(legend.title = element_blank())
  if (!is.null(colours)) p <- p + scale_colour_manual(values = colours)
  p
}

## Neutrophil object: saved original or recomputed
load_neutro_object <- function() {
  if (REPRO_MODE == "recompute") readRDS(RECOMP_SEURAT_560) else readRDS(SAVED_SEURAT_560)
}

## Read a 554 basedata matrix (tab-separated, header = barcodes, first column = gene)
read_count_txt <- function(file) {
  m <- utils::read.delim(file, sep = "\t", check.names = FALSE)   # header has one field fewer -> genes become row names
  Matrix::Matrix(as.matrix(m), sparse = TRUE)
}
