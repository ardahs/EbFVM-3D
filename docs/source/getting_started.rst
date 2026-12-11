Getting started
===============

Requirements
------------

- MATLAB
- Optional: MEX compilation for improved performance (see :doc:`extending`)

Installation
------------

Get the code from the `latest release
<https://github.com/ardahs/EbFVM-3D/releases/latest>`_ in one of two ways:

- **Toolbox:** download ``EbFVM-3D.mltbx`` and double click it to install, or
  run::

    matlab.addons.install("EbFVM-3D.mltbx")

  This puts the code on the MATLAB path, so ``runEbFVM`` and the functions in
  ``src/`` can be called from any folder.
- **Source code:** download the ``Source code (zip)`` archive and extract it.

Repository structure
--------------------

- ``src/`` — Core solver and numerical routines
- ``cases/`` — Benchmark and manuscript test cases
- ``figures/`` — Manuscript figures

External mesh data
------------------

Due to GitHub file-size limitations, the full mesh files are hosted separately on
Zenodo. These files are required to reproduce the benchmark results reported in
the manuscript.

https://doi.org/10.5281/zenodo.19432407

Please download the dataset and place the mesh files in your local working
directory before running the full cases.

Quick start
-----------

1. Download the required mesh files from Zenodo and place them in the appropriate
   local directory.
2. If you extracted the source code rather than installing the toolbox, add
   that folder to the MATLAB path, or make it your current folder.
3. Run a case, giving the geometry, analysis type, and convergence tolerance::

     runEbFVM("Dimple", "Isothermal", 1)

   ``runEbFVM`` with no inputs runs the Dimple geometry, isothermal, with
   tolerance 1.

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
