# Configuration file for the Sphinx documentation builder.
#
# For the full list of built-in configuration values, see the documentation:
# https://www.sphinx-doc.org/en/master/usage/configuration.html

from pathlib import Path

# -- Project information -----------------------------------------------------
# https://www.sphinx-doc.org/en/master/usage/configuration.html#project-information

project = "EbFVM-3D"
copyright = "2026, Suhaib Ardah"
author = "Suhaib Ardah"

# -- General configuration ------------------------------------------------
extensions = [
    "sphinxcontrib.matlab",  # MATLAB domain + autodoc support
    "sphinx.ext.autodoc",  # required alongside matlabdomain
    "sphinx.ext.napoleon",  # optional: Google/NumPy style docstrings
]

# Treat MATLAB as the default domain so you don't need the "mat:" prefix
primary_domain = "mat"

# Path to the root of your MATLAB source tree (absolute or relative to this file)
matlab_src_dir = Path(__file__).resolve().parents[2] / "src"

# Optional style tweaks (uncomment as desired)
# matlab_short_links = True          # cleaner MATLAB-like names e.g. ClassA vs mypkg.ClassA
# matlab_auto_link = "basic"         # auto-hyperlink "See also" references
# matlab_keep_package_prefix = False # hide the '+' prefix in rendered output
matlab_show_property_specs = True  # raw arguments-block validators (size/class constraints) displayed alongside the docstring-derived types

html_theme = "sphinx_rtd_theme"  # matches the Read the Docs look & feel
