function InfoSim = setCouplingTolerance(InfoSim, toleranceError)
% Set coupling tolerance
    InfoSim.BSModels.numericalOptions.solverCoupling.toleranceError = toleranceError;
end
