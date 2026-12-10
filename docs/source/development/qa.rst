Quality assurance
=================

We use quality assurance (QA) tooling to encourage development best practices and to
provide a consistent development environment for developers.

Ensure you have :ref:`installed the development tools <dev-install>` to use them.

Formatting source code with ``mh_style``
----------------------------------------

``mh_style`` is a source code formatter, which is part of the `MISS-HIT`_ tool suite for
MATLAB and Octave programming.

Run the code formatter on all source and test from within a terminal::

  mh_style .

The formatting settings are defined in the ``.miss_hit`` configuration file in the
project's root directory. The settings are based on MATLAB's `Coding Guidelines`_.


Linting source code with ``codeIssues``
---------------------------------------

MATLAB's ``codeIssues`` function can be used to identify issues in source code.

Run the code analyser on all source and test files from within a terminal::

  matlab -batch "buildtool check"

or from the MATLAB command line::

  buildtool check

The code analyser settings are defined in the ``codeAnalyserConfiguration.json`` file in
the project's root directory. The settings are based on MATLAB's `Coding Guidelines`_.


Running QA tools with ``pre-commit``
------------------------------------

We recommended running the QA tools whenever you commit new code, so that all code
committed follows the same conventions and standards. These can be run as "pre-commit
hooks", which are commands that ``git`` runs whenever you make a commit.

The `pre-commit`_ Python package provides a nice way to manage and run pre-commit hooks.
You can install the hooks, defined in ``.pre-commit-config.yaml``, with::

  pre-commit install

The hooks will be run on all files being committed when making a commit. You can also
run the hooks manually on the entire codebase within a terminal using::

  pre-commit run --all-files


.. _MISS-HIT: https://misshit.org/
.. _Coding Guidelines: https://github.com/mathworks/MATLAB-Coding-Guidelines
.. _codeIssues: https://uk.mathworks.com/help/matlab/ref/codeissues.html
.. _pre-commit: https://pre-commit.com/
