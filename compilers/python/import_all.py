import importlib
import json
import sys

LEFT_OUT = {'idlelib', 'test', 'tkinter', 'turtle', 'turtledemo', '_tkinter'}
NOISY = {'antigravity', 'this', '__hello__', '__phello__'}
NOT_ON_LINUX = {
    'msvcrt', 'nt', 'winreg', 'winsound', '_winapi', '_overlapped', '_msi', 'msilib', '_wmi',
    '_scproxy', '_android_support', '_apple_support', '_ios_support',
}

PYPY_GAPS = {'future_builtins', 'identity_dict', 'symtable', 'tracemalloc'}

names = getattr(sys, 'stdlib_module_names', None)

if names is None:
    with open(sys.argv[1]) as handle:
        names = json.load(handle)

if len(sys.argv) > 2:
    with open(sys.argv[2], 'w') as handle:
        json.dump(sorted(names), handle)

failed = []

skipped = LEFT_OUT | NOISY | NOT_ON_LINUX | (PYPY_GAPS if sys.implementation.name == 'pypy' else set())
wanted = sorted(set(names) - skipped)

for name in wanted:
    try:
        importlib.import_module(name)
    except Exception as error:
        failed.append(f'{name}: {type(error).__name__}: {error}')

print(f'{sys.implementation.name} {sys.version.split()[0]}: imported {len(wanted) - len(failed)} of {len(wanted)}')

for line in failed:
    print(f'FAILED {line}')

sys.exit(1 if failed else 0)
