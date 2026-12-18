function InfoSim = setCouplingTolerance(InfoSim, toleranceError)
    % Set coupling tolerance
    %
    % Args:
    %     InfoSim: The simulation information struct
    %     toleranceError: The numerical error tolerance
    %
    % Returns:
    %     The simulation information struct

    InfoSim.BSModels.numericalOptions.solverCoupling.toleranceError = toleranceError;
end
