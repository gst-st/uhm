"""Compile the actual action-observation bridge against an independently built Math Foundations."""
import argparse
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('kernel', type=Path, help='math-foundations/lean4-mf-kernel checkout (built)')
args = parser.parse_args()
network = ROOT / 'network'
subprocess.run(['lake', 'build', '+PhenomenalAccess', '+SevenClassification', '+ScaleOfActions'], cwd=network, check=True)
# lake supplies the external package's own dependencies. Pass local paths as
# positional arguments rather than interpolating paths into shell source.
# Build the actual bridge as an import for the observation-depth proof.
# A fresh directory prevents a stale .olean from satisfying this dependency.
with TemporaryDirectory(prefix='uhm-action-') as output:
    for source in ('ActionAccess', 'ActicaLimits', 'ObservationDepth', 'ContextLaw', 'ContextSpectrum'):
        subprocess.run(['lake', 'env', 'sh', '-c',
                        'export LEAN_PATH="$1:$2:$LEAN_PATH"; shift 2; exec lean "$@"',
                        'check-access', output, str(network / '.lake/build/lib/lean'),
                        '-DwarningAsError=true', '-R', str(ROOT),
                        '-o', str(Path(output) / f'{source}.olean'), str(ROOT / f'{source}.lean')],
                       cwd=args.kernel.resolve(), check=True)
