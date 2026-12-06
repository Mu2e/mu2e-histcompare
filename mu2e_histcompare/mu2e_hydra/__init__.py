"""A Hydra-style (JLab, arXiv:2403.00689) CNN classifier of DQM plot images: the
model, the renderer that turns a histogram into the image it was trained on, and the
CLI that trains one model per histogram.

Vendored from github.com/sophiemiddleton/mu2e-hydra (package `hydra_mu2e`, commit
3cd307d), which was a submodule of this repository until it was copied in here. Only
the part mu2e_histcompare.hydra calls, plus the training CLI it needs, is kept; the
synthetic-data study (benchmark, training_data) stayed there. realdata.collect used to
reach across into the other submodule for one directory-globbing helper (run_files);
that helper is inlined here, so nothing outside this package is imported.

Training, as referenced by mu2e_histcompare.hydra:

    python -m mu2e_histcompare.mu2e_hydra.realdata run ...
"""
