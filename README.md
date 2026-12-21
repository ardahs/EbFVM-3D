<!-- markdownlint-disable MD033 -->

# 3-D Element-based Finite Volume Method (EbFVM) for Interfacial Transport Dynamics

## Overview

This repository contains the MATLAB implementation of a three-dimensional
Element-based Finite Volume Method (EbFVM) for the simulation of interfacial
transport problems on unstructured meshes.

In its current form, the code is configured for lubrication simulations in
misaligned journal bearings, with support for both 2D isothermal and 3D thermal
analyses.

This code is associated with the paper:

**Modelling Heterogeneous Interfaces using Element-based Finite Volumes** <br>
by Suhaib Ardah, Francisco J. Profito and Daniele Dini <br>
Computer Methods in Applied Mechanics and Engineering (2026) <br>
[Read the paper](https://doi.org/10.1016/j.cma.2026.118986)

## Quickstart

### Install a release

Make sure you have MATLAB installed. R2023b+ is recommended.

Each [GitHub release](https://github.com/ardahs/EbFVM-3D/releases) provides
the code in two forms:

- **MATLAB toolbox:** download `EbFVM-3D-v1.2.3.mltbx` (for version 1.2.3)
  from the release assets and double-click it to install, or run:

  ```matlab
  matlab.addons.install("EbFVM-3D-v1.2.3.mltbx")
  ```

  This puts `runEbFVM` and the functions in `src/` on the MATLAB path, so they
  can be called from any folder.

- **Source zip:** download `Source code (zip)` from the release assets, extract
  it, and open MATLAB in the extracted folder. The same version can also be
  checked out with git, using the release tag (e.g. `v1.2.3`):

  ```bash
  git clone --branch v1.2.3 https://github.com/ardahs/EbFVM-3D.git
  ```

### Run the tests

To run the unit and regression tests from the MATLAB Command Window:

```matlab
buildtool test-unit test-regression
```

Or from a terminal:

```bash
matlab -batch "buildtool test-unit test-regression"
```

The build tool command accepts single or multiple test targets. E.g.
`buildtool test-unit`.

The regression tests run a small plain journal bearing case stored in the
repository (`data/regression/PlainJournal_Coarse.mat`) with the isothermal and
thermal analyses. See the
[testing guide](https://ardahs.github.io/EbFVM-3D/development/testing.html)
for details.

### Run a simulation

1. Download the
   [mesh files from Zenodo](https://doi.org/10.5281/zenodo.19432407)
   (`Dimple.mat`, `Herringbone.mat` and `SawTooth.mat`). With the source zip,
   place them in the `data/publication/` folder. With the toolbox, place them
   in a folder of your choice and make it the current MATLAB folder (or pass
   it as `DataFolder`, see below).
2. Call `runEbFVM` with the geometry, analysis type, and convergence tolerance.
   For example, to run the thermal analysis with the tolerance used for the
   paper results:

   ```matlab
   runEbFVM("Dimple", "Thermal", 1E-3)
   ```

   The geometry can be `"Dimple"`, `"Herringbone"` or `"SawTooth"`, and the
   analysis type `"Isothermal"` or `"Thermal"`. Use `"Isothermal"` and a larger
   tolerance for faster runs. `runEbFVM` with no inputs runs the Dimple
   geometry, isothermal, with tolerance 1. To read the mesh files from another
   folder, pass it as `DataFolder`, e.g.
   `runEbFVM("Dimple", "Thermal", 1E-3, DataFolder = "D:/meshes")`.

## Documentation

Full documentation, including requirements, available options, custom
geometries, extending the code, and references, is available at
<https://ardahs.github.io/EbFVM-3D/>.

## Development

Instructions for installing and using the development tools (documentation
build, code formatting, pre-commit hooks and publishing a release) are in the
[development documentation](https://ardahs.github.io/EbFVM-3D/development/index.html).

## Contributing

Contributions are welcome! Please see the
[contributing guidelines](CONTRIBUTING.md).

## Contact

Suhaib Ardah — <s.ardah19@imperial.ac.uk>
