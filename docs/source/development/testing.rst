Testing
=======

The tests live in ``tests/`` and are run with MATLAB's build tool. From the MATLAB
Command Window::

  buildtool test-unit test-regression

or from a terminal::

  matlab -batch "buildtool test-unit test-regression"

Either task can also be run on its own, e.g. ``buildtool test-unit``. Tests are assigned
to a task by their tag: ``TestTags = ["Unit"]`` or ``TestTags = ["Regression"]`` on the
test class.

Code coverage
-------------

To measure how much of the code in ``src/`` the tests cover, run::

  buildtool coverage

This runs all the tests, whatever their tag, and writes a coverage report in Cobertura
XML format to ``code-coverage/results.xml``. It also writes an HTML report to
``code-coverage/html/index.html``: open it in a browser to see the coverage of each file
and which lines the tests ran.

The CI workflow runs ``buildtool coverage`` on every push to ``main`` and every pull
request. It summarises the report with
`ReportGenerator <https://github.com/danielpalme/ReportGenerator-GitHub-Action>`_: the
run summary shows the coverage of each file, and the full report (XML and HTML) can be
downloaded as the ``code-coverage`` artifact.

Regression tests
----------------

``tests/RegressionTest.m`` runs a plain (untextured) journal bearing case twice: with
the ``Isothermal`` analysis and a coupling tolerance of 1, and with the ``Thermal``
analysis and a coupling tolerance of ``1e-3``. It compares the results against the stored
references in ``tests/reference/``. The compared values are the converged ``Xr``, ``Yr``,
``Ar`` and ``Br``, the 2D ``pHydro``, ``thetaHydro`` and ``H2H1`` fields, and the 3D
``T_fluid`` and ``mu`` fields, with a relative tolerance of ``1e-6``.

The case is read from ``data/regression/PlainJournal_Coarse.mat``, which is stored in
the repository. It is a coarse mesh (25 × 8 elements in the film plane, 10 layers across
the film; :math:`R=30\mathrm{mm}`, :math:`L=80\mathrm{mm}`, :math:`c=20\mu\mathrm{m}`).

The references are the output of the code at the time they were generated. They detect
changes in the results, but they are not checked against the values in the paper.

Updating the references
-----------------------

A failing regression test means the results have changed. If the change is not
intended, treat it as a bug. If it is intended, for example after fixing a bug in the
solver or changing the model, regenerate the references:

1. Make sure the change is the only difference from the last references, so the new
   values can be traced to it.

2. Regenerate the references, from the ``tests`` folder:

   .. code-block:: matlab

      generateRegressionReferences

   This overwrites ``tests/reference/PlainJournal_Isothermal.mat`` and
   ``tests/reference/PlainJournal_Thermal.mat``.

3. Run ``buildtool test-regression`` and check that it passes.

4. Commit the updated ``.mat`` files in their own commit, and say in the commit message
   and pull request what changed and why the new results are expected. Reviewers cannot
   see the numbers in the diff, so include a short comparison of the old and new values
   (e.g. ``Xr``, ``Yr``, ``Ar``, ``Br`` and the maximum pressure).

Do not regenerate the references only to make a failing test pass without knowing why
the results changed.
