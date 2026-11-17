# Computing environment

All panels in this repository were reproduced inside the apptainer image built from
[`r450.python310.ubuntu.22.04.v3.def`](r450.python310.ubuntu.22.04.v3.def), a verbatim copy of the definition file
of the validated image. Upstream: [decusInLabore/singularityInstance](https://github.com/decusInLabore/singularityInstance/blob/main/definition_files/r450.python310.ubuntu.22.04.def).

| item | value |
|---|---|
| base | `ubuntu:22.04` (docker bootstrap) |
| R | 4.5.0, built from source with shared library (for rpy2) |
| Python | 3.10, with rpy2, Jupyter Lab, nbconvert |
| other | Quarto 1.8.27, IRkernel, renv, Miniconda |
| validated image | `r450.python310.ubuntu.22.04.v3.sif`, SHA-256 `a1cf25cbd0069c07bd4aebce2f32d6489f2fe1e627370ef04d76a70a0e01b9b0` |
| definition file | SHA-256 `333ab2ab023d41921bf1e6bdd5e6456227f2b3cd04853e49a30febb419e2ea55` |

The image also bundles code-server and an AI assistant (Claude Science) with runscript entries to launch them. Neither is used by the analysis.

## 1. Build the image

Building needs root or user-namespace (`--fakeroot`) privileges and network access, and takes about 1–2 h (R is compiled from source).

```bash
# from the repo root
apptainer build --fakeroot r450.python310.ubuntu.22.04.v3.sif env/r450.python310.ubuntu.22.04.v3.def
# or, with root:
sudo apptainer build r450.python310.ubuntu.22.04.v3.sif env/r450.python310.ubuntu.22.04.v3.def
# SingularityCE accepts the same commands (singularity build ...)
```

If the cluster does not allow building (no fakeroot), build on a workstation with root and copy the `.sif` to the cluster.
Check the image:

```bash
apptainer exec r450.python310.ubuntu.22.04.v3.sif R --version | head -1                      # R version 4.5.0
apptainer exec r450.python310.ubuntu.22.04.v3.sif python3.10 -c "import rpy2; print(rpy2.__version__)"
```

## 2. Install the analysis R packages

The image provides the R/Python runtime. The single-cell packages are installed into a user library that the image sees through `R_LIBS_USER`:

```bash
export R_LIBS_USER=$HOME/R/library/R-4.5        # any writable path; bind it if outside $HOME
apptainer exec r450.python310.ubuntu.22.04.v3.sif Rscript env/install_r_packages.R
```

`install_r_packages.R` lists the package versions used for validation. Exact versions can be pinned with `renv` (installed in the image) if required.

## 3. Python for the notebooks

The notebooks use the image's Python 3.10 (rpy2, Jupyter, nbconvert). For the validation runs we used a venv created inside the image and kept on the host (`single_cell_venv_310`, with rpy2 3.6.7, nbconvert 7.16.6, nbformat 5.10.4, ipykernel 7.1.0). An equivalent:

```bash
apptainer exec r450.python310.ubuntu.22.04.v3.sif python3.10 -m venv --system-site-packages $HOME/venv/sc310
apptainer exec r450.python310.ubuntu.22.04.v3.sif $HOME/venv/sc310/bin/pip install nbstripout
```

## 4. Run

* Interactive: `apptainer run r450.python310.ubuntu.22.04.v3.sif jupyter` (Jupyter Lab on port 8888), open `workflow_*/notebooks/*.ipynb`.
* Batch on a Slurm cluster: see `slurm/` and the top-level README. Set `IMG=/path/to/r450.python310.ubuntu.22.04.v3.sif` and the R library (`RLIB_ROOT` / `R_LIBS`) in `slurm/lib/preamble.sh` or via the environment.
* Bind the data locations into the container (`--bind /data:/data`). The `config.R` file of each workflow points to the input data.
