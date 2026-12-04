EbFVM-3D documentation
======================

This repository contains the MATLAB implementation of a three-dimensional
Element-based Finite Volume Method (EbFVM) for the simulation of interfacial
transport problems on unstructured meshes.

The framework is developed for the modelling of heterogeneous interfaces and is
particularly well suited to coupled transport problems in complex domains. In its
current form, the code is configured for lubrication simulations in misaligned
journal bearings, with support for both 2D isothermal and 3D thermal analyses.

It includes the core solver, benchmark cases, and reference material required to
reproduce the results `reported in the manuscript <https://doi.org/10.5281/zenodo.19432407>`_
and to extend the framework to new geometries and applications.

.. toctree::
   :maxdepth: 2
   :caption: Contents:

   getting_started
   custom_geometry
   extending
   api/index
   references
   development/index
