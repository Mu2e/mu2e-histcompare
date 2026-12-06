"""Vision-LLM review of a DQM plot: the code that renders a histogram into an image
with its context and asks a vision model about it.

Vendored from github.com/sophiemiddleton/mu2e-vision (package `histcompare`, commit
82dd7be), which was a submodule of this repository until it was copied in here. Only
the part mu2e_histcompare.vision calls is kept; the study drivers (benchmark,
realdata, rulecheck, synthetic, report_figures, compare_tranad) stayed there.
"""
