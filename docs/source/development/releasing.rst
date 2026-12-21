Publishing a release
====================

Releases are created on GitHub, and a workflow then adds the toolbox to them:

1. On the repository's GitHub page, go to **Releases** and click **Draft a new release**.
2. Under **Choose a tag**, type a new tag of the form ``v1.2.3`` and create it on
   ``main``.
3. Write the release notes. **Generate release notes** gives a list of the merged pull
   requests to start from.
4. Click **Publish release**.

Publishing the release starts the release workflow (``.github/workflows/release.yml``).
It runs the CI checks, builds the toolbox with the version from the tag (e.g. 1.2.3) and
attaches it to the release as ``EbFVM-3D-v1.2.3.mltbx``. GitHub adds the source zip for
the tag automatically. The workflow fails, and no toolbox is attached, if the tag is not
on the ``main`` branch or does not have the form ``v1.2.3``. A re-run from the
**Actions** tab builds the same tagged commit again, so it only helps with temporary
failures. Otherwise, delete the release and its tag, fix the problem and create the
release again.

To build the toolbox locally, run ``buildtool package`` (version 0.0.0) or
``buildtool package("1.2.3")``. The toolbox is written to ``release/EbFVM-3D.mltbx``.
