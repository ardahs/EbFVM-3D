# 3-D Element-based Finite Volume Method (EbFVM) for Interfacial Transport Dynamics

## Overview

This repository contains the MATLAB implementation of a three-dimensional Element-based Finite Volume Method (EbFVM) for the simulation of interfacial transport problems on unstructured meshes.

In its current form, the code is configured for lubrication simulations in misaligned journal bearings, with support for both 2D isothermal and 3D thermal analyses.

This code is associated with the paper:

**Modelling Heterogeneous Interfaces using Element-based Finite Volumes** <br>
by Suhaib Ardah, Francisco J. Profito and Daniele Dini <br>
Computer Methods in Applied Mechanics and Engineering (2026) <br>
[Read the paper](https://doi.org/10.1016/j.cma.2026.118986)

## Quick start

1. Make sure you have MATLAB installed. Optionally, MEX compilation can be used for improved performance (see [extending the code](docs/source/extending.rst)).
2. Clone this repository:

   ```bash
   git clone https://github.com/ardahs/EbFVM-3D.git
   ```

3. Download the [mesh files from Zenodo](https://doi.org/10.5281/zenodo.19432407) and place them in your local working directory.
4. Set the geometry, analysis type, and convergence tolerance in `main.m`.
5. Run `main.m` in MATLAB.

## Running the Tests

To run the unit and regression tests from the MATLAB Command Window:

```matlab
buildtool test-unit test-regression
```

Or from a terminal:

```bash
matlab -batch "buildtool test-unit test-regression"
```

The build tool command accepts single or multiple test targets. E.g. `buildtool test-unit`.

## Documentation

Full documentation, including requirements, available options, custom geometries, extending the code, and references, is in the [`docs/`](docs/source/index.rst) folder.

## Contact

Suhaib Ardah — s.ardah19@imperial.ac.uk
