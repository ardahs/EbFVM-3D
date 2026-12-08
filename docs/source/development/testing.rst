Testing
=======

The tests live in ``tests/`` and are run with MATLAB's build tool. From the MATLAB
Command Window::

  buildtool test-unit test-regression

or from a terminal::

  matlab -batch "buildtool test-unit test-regression"

Either task can also be run on its own, e.g. ``buildtool test-unit``. Tests are assigned
to a task by their tag: ``TestTags = {'Unit'}`` or ``TestTags = {'Regression'}`` on the
test class.

Regression tests
----------------

``tests/RegressionTest.m`` runs each benchmark case (``Dimple``, ``Herringbone`` and
``SawTooth``) with the ``Isothermal`` analysis and a coupling tolerance of 1, and
compares the results against stored references in ``tests/reference/``. The compared
values are the converged ``Xr``, ``Yr``, ``Ar`` and ``Br`` and the 2D ``pHydro``,
``thetaHydro`` and ``H2H1`` fields, with a relative tolerance of ``1e-6``.

The tests need the benchmark files from `Zenodo`_ (12.9 GB in total). Put them in
``tests/data/``, or set the ``EBFVM_DATA_DIR`` environment variable to the folder that
holds them. A test fails if its file is missing. A full run takes about 30 minutes and
the largest case needs about 16 GB of RAM.

The references are the output of the code at the time they were generated. They detect
changes in the results, but they are not checked against the values in the paper.

Updating the references
-----------------------

A failing regression test means the results have changed. If the change is not
intended, treat it as a bug. If it is intended, for example after fixing a bug in the
solver or changing the model, regenerate the references:

1. Make sure the change is the only difference from the last references, so the new
   values can be traced to it.

2. Regenerate the references for the affected cases, from the ``tests`` folder:

   .. code-block:: matlab

      generateRegressionReferences                  % all cases
      generateRegressionReferences({'Dimple'})      % only the given cases

   This overwrites ``tests/reference/<Geometry>_Isothermal.mat``.

3. Run ``buildtool test-regression`` and check that it passes.

4. Commit the updated ``.mat`` files in their own commit, and say in the commit message
   and pull request what changed and why the new results are expected. Reviewers cannot
   see the numbers in the diff, so include a short comparison of the old and new values
   (e.g. ``Xr``, ``Yr``, ``Ar``, ``Br`` and the maximum pressure).

Do not regenerate the references only to make a failing test pass without knowing why
the results changed.

.. _Zenodo: https://doi.org/10.5281/zenodo.19432407
