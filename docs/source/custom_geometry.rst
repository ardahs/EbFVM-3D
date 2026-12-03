Mesh generation and geometry input
==================================

The repository includes predefined geometries for the manuscript cases. However,
users may also use the code with other geometries by generating and importing the
required mesh data.

Custom meshes can be generated using standard mesh generation and preprocessing
software such as:

- Abaqus
- Gmsh
- ANSYS Meshing
- other equivalent software

Required mesh information
-------------------------

To use a custom geometry, the mesh input must provide the information required by
the EbFVM data structures, including:

- nodal coordinates
- element connectivity
- surrounding-node information
- surrounding-element information
- boundary-condition information associated with nodes and boundary edges
