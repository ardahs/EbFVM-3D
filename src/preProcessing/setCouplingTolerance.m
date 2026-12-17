function info_sim = setCouplingTolerance(info_sim, tolerance_error)
    % Set coupling tolerance
    %
    % Args:
    %     info_sim: The simulation information struct
    %     tolerance_error: The numerical error tolerance
    %
    % Returns:
    %     The simulation information struct

    info_sim.BSModels.numericalOptions.solverCoupling.toleranceError = tolerance_error;
end
