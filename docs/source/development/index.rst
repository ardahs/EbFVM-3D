EbFVM-3D development
====================

Documentation for set-up and usage of the EbFVM-3D development tools.

To install the development tools (Python 3 is required):

.. _dev-install:

1. Create and activate a virtual environment (optional but recommended):

   .. code-block:: bash

      python -m venv .venv
      source .venv/bin/activate   # On Windows: .venv\Scripts\activate

2. Install the documentation dependencies:

   .. code-block:: bash

      pip install -r dev-requirements.txt

.. toctree::
   :maxdepth: 1

   documentation
   qa
   testing
   releasing
