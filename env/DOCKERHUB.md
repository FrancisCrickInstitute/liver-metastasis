# Container image from Docker Hub

The apptainer image used to validate every panel in this repository (`r450.python310.ubuntu.22.04.v3.sif`, SHA-256 `a1cf25cbd0069c07bd4aebce2f32d6489f2fe1e627370ef04d76a70a0e01b9b0`, built from [`r450.python310.ubuntu.22.04.v3.def`](r450.python310.ubuntu.22.04.v3.def)) is available on Docker Hub, so it does not need to be built (section 1 of [README.md](README.md)):

| Image | Tag | Digest |
|---|---|---|
| [`boeings/r450.python310.ubuntu.22.04`](https://hub.docker.com/r/boeings/r450.python310.ubuntu.22.04) | `2026.11` (also `latest`) | `sha256:224110de13b8c71294e0c37d544dd55e982d7187ce8a953ad952a9fdb59b1b2c` |

The Docker image is the unchanged file system of the validated `.sif`, packed as one OCI layer (linux/amd64, 4.7 GB).

```bash
# Apptainer (Singularity 3.x: replace `apptainer` by `singularity`)
apptainer pull r450.python310.ubuntu.22.04_2026.11.sif docker://boeings/r450.python310.ubuntu.22.04:2026.11
apptainer exec r450.python310.ubuntu.22.04_2026.11.sif R --version

# Docker
docker pull boeings/r450.python310.ubuntu.22.04:2026.11
docker run --rm -it -v "$PWD":/work -w /work boeings/r450.python310.ubuntu.22.04:2026.11
```

To pin the exact image, pull by digest: `docker://boeings/r450.python310.ubuntu.22.04@sha256:224110de13b8c71294e0c37d544dd55e982d7187ce8a953ad952a9fdb59b1b2c`.

Use the pulled file wherever the README and `slurm/lib/preamble.sh` expect the image:

```bash
export IMG=/path/to/r450.python310.ubuntu.22.04_2026.11.sif
```

Then continue with section 2 of [README.md](README.md) (R packages) and section 3 (Python venv).

The pulled image starts `bash` with `apptainer run`. Instead of `apptainer run <sif> jupyter`, use
`apptainer exec "$IMG" jupyter lab --ip=0.0.0.0 --port=8888 --no-browser`.
