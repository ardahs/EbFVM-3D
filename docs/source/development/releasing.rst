Publishing a release
====================

To publish a release, tag a commit on ``main`` and push the tag:

.. code-block:: bash

   git tag v1.2.3
   git push origin v1.2.3

The release workflow (``.github/workflows/release.yml``) runs the CI checks, builds the
toolbox with the version from the tag (e.g. 1.2.3) and attaches ``EbFVM-3D.mltbx`` to a
new GitHub release. GitHub adds the source zip for the tag automatically. The workflow
fails if the tagged commit is not on the ``main`` branch.

To build the toolbox locally, run ``buildtool package`` (version 0.0.0) or
``buildtool package("1.2.3")``. The toolbox is written to ``release/EbFVM-3D.mltbx``.
