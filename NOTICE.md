# Source notes

The original credential repository includes the GNU General Public License, version 3. Its [license text](LICENSE) and the copies distributed with the two native source trees are included here. Individual source notices remain in place.

* [Weight-9 signer](native/v54/author2026) derives from [Tag-Friendly Lattice Sampler and Applications](https://github.com/tagfriendlysampler/tag-friendly_sampler), revision `5eb0717e266cc51843718b7ea47063a4c9f7177c`. The adaptation changes the weight and verification bounds, uses the subring tag embedding in `tag9.c`, and accepts a reserved tag rank. The blind issuance bridge is in `tools/v54_weight9_blind_native.c`.
* [Presentation backend](native/degree64-ours146) adapts the AGJLRS24 lattice credential implementation. The 146-slot relation, C4 rejection profile, proof serialization and benchmark drivers are specific to this experiment. The counter header credits the [Kyber reference implementation](https://github.com/pq-crystals/kyber). The compatibility header supplies diagnostic backtrace stubs for Cygwin. The four-square routines in `native/upstream` come from the credential source tree.
* The December 2026 artifact packages the experimental code with relative paths, an explicit list of signer source digests, and a local build entry point. The wrapper checks the newly built signer against its build-time digest. It does not rely on a precompiled DLL. The benchmark writes fresh measurements without ranking them against hard-coded historical timings.

The toolchains, external Python packages and standalone benchmark programs of other authors are separate dependencies. Published figures and baseline results are identified in [the data notes](data/README.md).
