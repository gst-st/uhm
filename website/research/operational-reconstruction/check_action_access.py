"""Compile the actual action-observation bridge against an independently built Math Foundations."""
import argparse
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('kernel', type=Path, help='math-foundations/lean4-mf-kernel checkout (built)')
parser.add_argument('--replay-kernels', action='store_true',
                    help='also replay the reconstruction theorem and its dependencies in three kernels')
args = parser.parse_args()
network = ROOT / 'network'
subprocess.run(['lake', 'build', '+PhenomenalAccess', '+SevenClassification', '+ScaleOfActions', '+JointMotion'], cwd=network, check=True)
# lake supplies the external package's own dependencies. Pass local paths as
# positional arguments rather than interpolating paths into shell source.
# Build the actual bridge as an import for the observation-depth proof.
# A fresh directory prevents a stale .olean from satisfying this dependency.
with TemporaryDirectory(prefix='uhm-action-') as output:
    launch = ['lake', 'env', 'sh', '-c',
              'export LEAN_PATH="$1:$2:$LEAN_PATH"; shift 2; exec "$@"',
              'check-access', output, str(network / '.lake/build/lib/lean')]
    for source in ('ActionAccess', 'ActicaLimits', 'ObservationDepth', 'ContextLaw',
                   'ContextSpectrum', 'RefusalObservation'):
        subprocess.run([*launch, 'lean',
                        '-DwarningAsError=true', '-R', str(ROOT),
                        '-o', str(Path(output) / f'{source}.olean'), str(ROOT / f'{source}.lean')],
                       cwd=args.kernel.resolve(), check=True)
    if args.replay_kernels:
        from network.audit_lean import replay
        claims = ['classification', 'depthTwo', 'complete', 'faithful', 'irreducible', 'reconstruction',
                  'dichotomy', 'threeControl', 'sevenControl', 'Rank.coordinate', 'Rank.independent',
                  'Rank.canonical', 'Rank.advance']
        replay([*launch, 'leanexport', 'RefusalObservation', '--',
                *('UHM.RefusalObservation.' + name for name in claims)], output, args.kernel.resolve())
