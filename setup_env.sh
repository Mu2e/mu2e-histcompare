# Environment for mu2e-histcompare on a Mu2e gpvm, without installing it: the cvmfs "ana"
# env (uproot, hist, scipy, matplotlib, torch, yaml) plus the Mu2e/DQM python package
# (github.com/Mu2e/DQM) and this directory.
#
#   export DQM_DIR=/path/to/DQM            # optional; otherwise ../DQM or ../../DQM is used
#   source mu2e-histcompare/setup_env.sh

_MH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

export PATH="/cvmfs/mu2e.opensciencegrid.org/env/ana/current/bin:$PATH"
export PYTHONPATH="$_MH${PYTHONPATH:+:$PYTHONPATH}"

_DQM=""
for _d in "${DQM_DIR:-}" "$_MH/../DQM" "$_MH/../../DQM"; do
    if [ -n "$_d" ] && [ -d "$_d/python/dqm" ]; then _DQM="$(cd "$_d" && pwd)"; break; fi
done
if [ -n "$_DQM" ]; then
    export PYTHONPATH="$_DQM/python:$PYTHONPATH"
else
    echo "WARNING: Mu2e/DQM not found; clone github.com/Mu2e/DQM and set DQM_DIR"
fi
export MPLBACKEND=Agg
unset _d _DQM _MH
