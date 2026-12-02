Development
===========

Documentation structure
-----------------------

The documentation sources live in ``docs/source/`` and are written in
reStructuredText:

- ``index.rst``: project introduction and the root table of contents
- ``getting_started.rst``: requirements, repository structure, mesh data, options,
  runtime and reproducibility
- ``custom_geometry.rst``: mesh generation and geometry input
- ``extending.rst``: transient extensions and performance optimisation
- ``api/``: API reference generated with autodoc, one page per folder in ``src/``
  (add a new page and list it in ``api/index.rst`` when adding a folder)
- ``references.rst``: related publications and contact
- ``development.rst``: this page
- ``conf.py``: Sphinx configuration

New pages must be added to the ``toctree`` in ``index.rst``. MATLAB sources in
``src/`` are picked up through ``sphinxcontrib-matlabdomain``; the header comment
of each routine is used as its documentation, unprocessed.

Building the documentation locally
----------------------------------

The documentation is built with `Sphinx <https://www.sphinx-doc.org/>`_. Python 3
is required.

1. Create and activate a virtual environment (optional but recommended):

   .. code-block:: bash

      python -m venv .venv
      source .venv/bin/activate   # On Windows: .venv\Scripts\activate

2. Install the documentation dependencies:

   .. code-block:: bash

      pip install -r dev-requirements.txt

3. Build the HTML documentation from the repository root:

   .. code-block:: bash

      sphinx-build -b html docs/source docs/build/html

4. Open ``docs/build/html/index.html`` in your browser.
