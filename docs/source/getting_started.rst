Getting started
===============

Requirements
------------

- MATLAB
- Optional: MEX compilation for improved performance (see :doc:`extending`)

Repository structure
--------------------

- ``src/`` — Core solver and numerical routines
- ``cases/`` — Benchmark and manuscript test cases
- ``data/publication/`` — Mesh files downloaded from Zenodo (not tracked by git)
- ``data/regression/`` — Small mesh used by the regression tests
- ``figures/`` — Manuscript figures

External mesh data
------------------

Due to GitHub file-size limitations, the full mesh files are hosted separately on
Zenodo. These files are required to reproduce the benchmark results reported in
the manuscript.

https://doi.org/10.5281/zenodo.19432407

Please download the dataset and place the mesh files in the ``data/publication/``
folder in the repository root before running the full cases.

Quick start
-----------

1. Download the required mesh files from Zenodo and place them in the
   ``data/publication/`` folder.
2. Add the repository folder to the MATLAB path, or make it your current folder.
3. Run a case, giving the geometry, analysis type, and convergence tolerance::

     runEbFVM("Dimple", "Isothermal", 1)

   ``runEbFVM`` with no inputs runs the Dimple geometry, isothermal, with
   tolerance 1.
   If there is no ``data/publication/`` folder (for example, with the installed
   toolbox), the mesh files are read from the current folder.
   To read the mesh files from another folder, pass it as ``DataFolder``::

     runEbFVM("Dimple", "Isothermal", 1, DataFolder = "D:/meshes")

Options
-------

**Geometry**

- ``Dimple``
- ``Herringbone``
- ``SawTooth``

**Analysis**

- ``Isothermal``
- ``Thermal``

**Tolerance error**

``toleranceError`` controls only the convergence criterion of the coupled
iterative procedure. It does not affect the EbFVM discretisation itself.

Runtime and reproducibility
---------------------------

For faster runs:

- use ``analysisType = "Isothermal"``
- use a larger ``toleranceError``

To reproduce the paper results:

- use ``analysisType = "Thermal"`` and ``toleranceError = 1e-3``, i.e.
  ``runEbFVM("Dimple", "Thermal", 1e-3)``
