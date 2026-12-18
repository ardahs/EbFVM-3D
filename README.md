<!-- markdownlint-disable MD033 -->

# 3-D Element-based Finite Volume Method (EbFVM) for Interfacial Transport Dynamics

[![CI](https://github.com/ardahs/EbFVM-3D/actions/workflows/ci.yml/badge.svg)](https://github.com/ardahs/EbFVM-3D/actions/workflows/ci.yml)
[![Docs](https://github.com/ardahs/EbFVM-3D/actions/workflows/docs.yml/badge.svg)](https://github.com/ardahs/EbFVM-3D/actions/workflows/docs.yml)

## Overview

This repository contains the MATLAB implementation of a three-dimensional
Element-based Finite Volume Method (EbFVM) for the simulation of interfacial
transport problems on unstructured meshes.

In its current form, the code is configured for lubrication simulations in
misaligned journal bearings, with support for both 2D isothermal and 3D thermal
analyses.

This code is associated with the paper:

**Modelling Heterogeneous Interfaces using Element-based Finite Volumes** <br>
by Suhaib Ardah, Francisco J. Profito and Daniele Dini <br> Computer Methods in
Applied Mechanics and Engineering (2026) <br> [Read the
paper](https://doi.org/10.1016/j.cma.2026.118986)

## Quick start

1. Make sure you have MATLAB installed. Optionally, MEX compilation can be used
   for improved performance (see [extending the
   code](https://ardahs.github.io/EbFVM-3D/extending.html)).
2. Clone this repository:

   ```bash
   git clone https://github.com/ardahs/EbFVM-3D.git
   ```

3. Download the [mesh files from
   Zenodo](https://doi.org/10.5281/zenodo.19432407) (`Dimple.mat`,
   `Herringbone.mat` and `SawTooth.mat`) and place them in the
   `data/publication/` folder.
4. Open MATLAB in the repository root folder and call `runEbFVM` with the
   geometry, analysis type, and convergence tolerance. For example, to run the
   thermal analysis with the tolerance used for the paper results:

   ```matlab
   runEbFVM("Dimple", "Thermal", 1E-3)
   ```

   The geometry can be `"Dimple"`, `"Herringbone"` or `"SawTooth"`, and the
   analysis type `"Isothermal"` or `"Thermal"`. Use `"Isothermal"` and a larger
   tolerance for faster runs. `runEbFVM` with no inputs runs the Dimple
   geometry, isothermal, with tolerance 1. To read the mesh files from another
   folder, pass it as `DataFolder`, e.g. `runEbFVM("Dimple", "Thermal", 1E-3,
   DataFolder = "D:/meshes")`.

## Running the Tests

To run the unit and regression tests from the MATLAB Command Window:

```matlab
buildtool test-unit test-regression
```

Or from a terminal:

```bash
matlab -batch "buildtool test-unit test-regression"
```

The build tool command accepts single or multiple test targets. E.g. `buildtool
test-unit`.

The regression tests run a small plain journal bearing case stored in the
repository (`data/regression/PlainJournal_Coarse.mat`) with the isothermal and
thermal analyses. See the [testing
guide](https://ardahs.github.io/EbFVM-3D/development/testing.html) for details.

## Documentation

Full documentation, including requirements, available options, custom
geometries, extending the code, and references, is available at
<https://ardahs.github.io/EbFVM-3D/>.

## Development

Instructions for installing and using the development tools (documentation
build, code formatting and pre-commit hooks) are in the [development
documentation](https://ardahs.github.io/EbFVM-3D/development/index.html).

## Contributing

Contributions are welcome! Please see the [contributing
guidelines](CONTRIBUTING.md).

## Contact

Suhaib Ardah — <s.ardah19@imperial.ac.uk>
