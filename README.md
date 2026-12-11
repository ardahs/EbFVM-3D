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

## Quick start

1. Make sure you have MATLAB installed. Optionally, MEX compilation can be used
   for improved performance (see
   [extending the code](https://ardahs.github.io/EbFVM-3D/extending.html)).
2. Get the code from the
   [latest release](https://github.com/ardahs/EbFVM-3D/releases/latest) in one
   of two ways:
   - **Toolbox:** download `EbFVM-3D.mltbx` and double click it to install, or
     run:

     ```matlab
     matlab.addons.install("EbFVM-3D.mltbx")
     ```

     This puts the code on the MATLAB path, so `runEbFVM` and the functions in
     `src/` can be called from any folder.
   - **Source code:** download the `Source code (zip)` archive and extract it.
3. Download the
   [mesh files from Zenodo](https://doi.org/10.5281/zenodo.19432407)
   (`Dimple.mat`, `Herringbone.mat` and `SawTooth.mat`) and place them in the
   folder you will run MATLAB from: any working folder if you installed the
   toolbox, or the extracted source folder otherwise.
4. Open MATLAB in that folder and call `runEbFVM` with the
   geometry, analysis type, and convergence tolerance. For example, to run the
   thermal analysis with the tolerance used for the paper results:

   ```matlab
   runEbFVM("Dimple", "Thermal", 1E-3)
   ```

   The geometry can be `"Dimple"`, `"Herringbone"` or `"SawTooth"`, and the
   analysis type `"Isothermal"` or `"Thermal"`. Use `"Isothermal"` and a larger
   tolerance for faster runs. `runEbFVM` with no inputs runs the Dimple
   geometry, isothermal, with tolerance 1.

## Running the Tests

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

## Publishing a new release

To publish a release, tag a commit on `main` and push the tag:

```sh
git tag v1.2.3
git push origin v1.2.3
```

The release workflow runs the CI checks, builds the toolbox with version specified (e.g., 1.2.3)
and attaches it to a new GitHub release. It fails if the tagged commit is not on the `main` branch.

## Documentation

Full documentation, including requirements, available options, custom
geometries, extending the code, and references, is available at
<https://ardahs.github.io/EbFVM-3D/>.

## Development

Instructions for installing and using the development tools (documentation
build, code formatting and pre-commit hooks) are in the
[development documentation](https://ardahs.github.io/EbFVM-3D/development/index.html).

## Contributing

Contributions are welcome! Please see the
[contributing guidelines](CONTRIBUTING.md).

## Contact

Suhaib Ardah — <s.ardah19@imperial.ac.uk>
