# mu2e-histcompare

Three ways to compare a Mu2e DQM histogram with a golden reference run, behind one interface:

| method   | what it is                                                        | needs                                   | lives in |
|----------|-------------------------------------------------------------------|-----------------------------------------|----------|
| `ks`     | Kolmogorov–Smirnov test, Mu2e/DQM `dqm.hist.compare` (standard)    | Mu2e/DQM                                | this repo (`mu2e_histcompare/ks.py`) |
| `vision` | vision LLM sees reference + input plot + written plot instructions | a model (Anthropic API or LiteLLM)      | this repo (`mu2e_histcompare/mu2e_vision/`, from [mu2e-vision](https://github.com/sophiemiddleton/mu2e-vision)) |
| `hydra`  | Hydra-style CNN, one per histogram, input plot only                | trained models (`<histogram>.pt`)       | this repo (`mu2e_histcompare/mu2e_hydra/`, from [mu2e-hydra](https://github.com/sophiemiddleton/mu2e-hydra)) |

Each method returns the same `Result(method, histogram, verdict, score, detail, evidence)`. The verdict is GOOD/BAD (None if the method can't judge that plot). The score is the KS probability for `ks`, P(BAD) for `hydra`, and None for `vision`. `detail` holds the KS status, the model's full answer, or the model file; `evidence` the numbers behind the verdict (KS status, probability and largest CDF difference; hydra P(BAD), threshold and model).

## Install

One pip package carries all three methods, and the plot instructions
(`mu2e_histcompare/_instructions/*.yaml`) are bundled, so `--instructions crv_real_draft`
works without a checkout. Mu2e/DQM is not on PyPI, so install it in the same command:

```bash
DQM='mu2e-dqm[hist,plot] @ git+https://github.com/Mu2e/DQM.git#subdirectory=python'
pip install "$DQM" 'mu2e-histcompare @ git+https://github.com/Mu2e/mu2e-histcompare.git'
#   extras: [vision] openai + anthropic clients, [hydra] torch, [test] pytest
pip install "$DQM" -e './mu2e-histcompare[vision,hydra,test]'      # from a clone
```

There are no submodules: the vision and hydra code is vendored into this repository
(`mu2e_histcompare/mu2e_vision/`, `mu2e_histcompare/mu2e_hydra/` — each `__init__.py`
records the commit it was copied from), so a plain clone or install is complete.

The HYDRA models (`<histogram>.pt`) are not packaged: they are trained per dataset with
`python -m mu2e_histcompare.mu2e_hydra.realdata run ...` and passed as `--hydra-models DIR`.

**On a Mu2e gpvm without installing:**

```bash
source mu2e-histcompare/setup_env.sh     # cvmfs ana env + Mu2e/DQM (DQM_DIR, ../DQM or ../../DQM)
```

## Command line

```bash
python -m mu2e_histcompare \
    --input  dqm.mu2e.cosmics_crv.run125846.root \
    --reference dqm.mu2e.cosmics_crv.run125026.root \
    --method ks vision hydra \
    --instructions crv_real_draft \
    --base-url https://litellm.fnal.gov/v1 --model azure/claude-opus-5-5 \
    --hydra-models path/to/mu2e-hydra/results/real-006-001-C/models \
    --out results.csv
```

- Histograms: `--hist crvRecoDQM/PEr ...`, or by default every plot in `--instructions` (a bundled name such as `crv_real_draft`, or a YAML path).
- `ks` only: `--method ks --hist ...` (no model, no torch needed).
- `vision`: needs `--instructions` and `--model`; for LiteLLM, set `LITELLM_API_KEY`.
- `hydra`: needs `--hydra-models`; train them with `python -m mu2e_histcompare.mu2e_hydra.realdata run ...`. Plots without a model get no verdict.

## Python

```python
from dqm.hist.read import open_file
from mu2e_histcompare import ks, vision, hydra

with open_file(run) as f, open_file(ref) as fr:
    h, r = f.read("crvRecoDQM/PEr"), fr.read("crvRecoDQM/PEr")
    ks.compare(h, r, "crvRecoDQM/PEr")
    hydra.compare(h, "crvRecoDQM/PEr", models_dir)
    vision.compare(h, r, "crvRecoDQM/PEr", instruction, vision.make_reviewer("azure/claude-opus-5-5", "https://litellm.fnal.gov/v1"))
```

## Tests

```bash
python -m pytest tests      # toy histograms; vision uses a stub reviewer, hydra an untrained CNN
```
