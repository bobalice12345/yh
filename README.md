# TetraCred

TetraCred is a research implementation of blind credential issuance and selective presentation. It maps each degree-256 polynomial into four degree-64 channels. The presentation witness occupies 146 slots. ML-DSA-87 authenticates the issuer material outside the presentation proof.

## Check the published measurements

From the repository root, run `python tools/check_data.py` with Python 3.10 or later. This check uses the standard library and reads only the archived tables. [Data notes](data/README.md) describe the timing boundaries and the source of each comparison.

| Warm presentation | Samples | Prove, mean (ms) | Verify, mean (ms) |
|:--|--:|--:|--:|
| TetraCred | 100 | 208.78 | 101.61 |
| AGJLRS24 | 30 | 511.75 | 240.71 |

These measurements exclude initialization and proof serialization. A separate series of 30 cold runs gave a 95th-percentile proof length of 45,258 bytes. See [individual timings](data/02_same_host_raw_all_schemes.csv) and [serialized proof sizes](data/raw/cold_backend_raw.csv).

## Build and run

The native experiment targets 64-bit Windows on x86 with AES and SSE4.1. It uses two separate toolchains.

* The signer uses MinGW-w64 UCRT64 GCC with FLINT, GMP and MPFR headers and libraries.
* The proof backend uses the SageMath 9.3 Cygwin runtime with GCC 10.2, CMake 3.20, Make, FLINT, Arb, GMP and MPFR. Its CMake file expects the Sage local prefix at `/opt/sagemath-9.3/local` inside Cygwin.

Use a short checkout path. In PowerShell, set the two example paths to your installations. The Python measurements used CPython 3.10. The vendor directory is local and can be replaced by setting `TETRACRED_PQ` to the directory containing pqcrypto 0.3.4.

```powershell
$env:TETRACRED_UCRT = '<UCRT64 bin directory>'
$env:TETRACRED_SAGE = '<SageMath runtime directory containing bin and opt>'
python -m pip install -r requirements.txt
python -m pip install --target vendor/pqcrypto-site pqcrypto==0.3.4
.\run.ps1
```

The script checks the data, runs the Python tests, verifies signer source digests, builds the native targets and runs one fresh credential lifecycle. It then calls the native verifier with the public input and proof only, and checks rejection of truncation, trailing data, a changed header and a changed payload. The signer digest applies to the local build. Independent builds can produce different binaries.

For a longer run, use `.\run.ps1 -Trials 30 -Warm 100 -Cold 30 -Slots 100`. The optional benchmarks reuse the first run's temporary witness outside the stage timers. Results go to a fresh directory under `build/`. The recorded baselines are separate from these runs. No external baseline is downloaded or executed.

## Source guide

* [Credential flow](tools/run_ccs_full_flow_benchmark.py) connects setup, key generation, issuance, unblinding, presentation and verification.
* [Signer bridge](tools/v54_weight9_blind_core.py) and [native sampler](native/v54/author2026/src) implement the weight-9 issuance experiment.
* [Python relation](source/src/lattice_ac_exact) defines the credential equation, witness layout, constraints and certificate bindings.
* [Native SHOW](native/degree64-ours146) contains the prover, verifier, codec and benchmarks. C4 uses the `ours146_product3` target. The unsuffixed target is the earlier comparison profile.
* [Plots](plots) contains the figure scripts. On Windows, install `plots/requirements.txt` and run `python plots/columns.py` with Times New Roman installed. The script checks the bar geometry in both generated PDFs. MATLAB users can run `plot_worker_scaling` from the plots directory.

## Scope

The benchmark generates its own keys and synthetic attributes. Each trial uses a fresh issuer and tag rank zero. The harness checks the issuance opening locally and does not attach a public issuance proof. Its issuance byte count covers the request and response fields used by that harness. The native public verifier checks the presentation proof. Certificate and presentation bindings are checked separately by Python.

This prototype does not establish a concrete 128-bit quantum security bound or a full multi-session credential reduction. Use synthetic inputs only. Keep `build/` private, especially after an interrupted run. See [source notes](NOTICE.md) for the upstream components and changes.
