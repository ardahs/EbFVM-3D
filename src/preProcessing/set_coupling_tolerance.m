function InfoSim = set_coupling_tolerance(InfoSim, toleranceError)
% Set coupling tolerance
    InfoSim.BSModels.numericalOptions.solverCoupling.toleranceError = toleranceError;
end
