Extending the code
===================

Steady-state formulation and transient extensions
-------------------------------------------------

The present implementation is formulated for steady-state problems.

However, transient effects can be incorporated in a relatively straightforward
manner through the existing source-term structures. In particular:

- transient contributions in the thermal energy equation can be introduced in
  ``EnergyFluid.m`` through ``gridCFDNodes_3D.sTS``
- transient contributions in the generalised Reynolds equation can be introduced
  in ``GRE_lubricantTransport.m`` through ``gridCFDNodes.sT``

Performance optimisation
------------------------

For improved runtime performance, the ``sorSolver_FVMbE_JFO`` routine may be
converted to a `MEX function <https://uk.mathworks.com/help/matlab/ref/mex.html>`_
to accelerate execution.
