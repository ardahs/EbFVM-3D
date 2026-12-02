Quality assurance
=================

We use quality assurance tooling to encourage development best practices and to provide
a consistent development environment for developers.

Ensure you have :ref:`installed the development tools <dev-install>` to use them.

Formatting source code with ``mh_style``
----------------------------------------

``mh_style`` is a source code formatter, which is part of the `MISS-HIT`_ tool suite for
MATLAB and Octave programming.

Run the code formatter on all source and test from within a terminal::

  mh_style .

The formatting settings are defined in the ``.miss_hit`` configuration file in the
project's root directory. The settings are based on MATLAB's `Coding Guidelines`_.


.. _MISS-HIT: https://misshit.org/
.. _Coding Guidelines: https://github.com/mathworks/MATLAB-Coding-Guidelines
