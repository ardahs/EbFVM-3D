function InfoSim = initialiseCase(geometry, analysisType, toleranceError)
% Load a saved simulation case and initialise the requested analysis settings
%
% Args:
%     geometry: The name of the type of mesh geometry
%     analysisType: The type of analysis to perform
%     toleranceError: The numerical error tolerance
%
% Returns:
%     The simulation information struct

    [fileName, geometryName] = selectMatFile(geometry);

    fprintf('\n');
    fprintf('***************************************************  L O A D   S I M U L A T I O N  *************************************************\n');
    fprintf('* Geometry Type       : %s\n', geometryName);
    fprintf('* Analysis Type       : %s\n', analysisType);
    fprintf('* Source File         : %s\n', fileName);
    fprintf('* Status              : Loading simulation data...\n');
    fprintf('************************************************************************************************************************************\n');
    fprintf('\n');

    InfoSim = loadInputFile(fileName);

    plotMesh(InfoSim, geometryName);

    InfoSim = setAnalysisType(InfoSim, analysisType);

    InfoSim = setCouplingTolerance(InfoSim, toleranceError);

%% Display successful loading message
    fprintf('\n');
    fprintf('************************************************  L O A D I N G   C O M P L E T E D  ************************************************\n');
    fprintf('* Geometry Type       : %s\n', geometryName);
    fprintf('* Analysis Type       : %s\n', InfoSim.solverType);
    fprintf('* Source File         : %s\n', fileName);
    fprintf('* Tolerance Error     : %.3e\n', InfoSim.BSModels.numericalOptions.solverCoupling.toleranceError);
    fprintf('* Status              : Simulation data loaded successfully.\n');
    fprintf('************************************************************************************************************************************\n');
    fprintf('\n');

end % *** END FUNCTION % **************************************************************************************************************************************
