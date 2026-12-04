function InfoSim = initialiseCase(geometry, analysisType, toleranceError)
% Load a saved simulation case and initialise the requested analysis settings

    [fileName, geometryName] = select_mat_file(geometry);

    fprintf('\n');
    fprintf('***************************************************  L O A D   S I M U L A T I O N  *************************************************\n');
    fprintf('* Geometry Type       : %s\n', geometryName);
    fprintf('* Analysis Type       : %s\n', analysisType);
    fprintf('* Source File         : %s\n', fileName);
    fprintf('* Status              : Loading simulation data...\n');
    fprintf('************************************************************************************************************************************\n');
    fprintf('\n');

    InfoSim = load_input_file(fileName);

    plot_mesh(InfoSim);

    InfoSim = set_analysis_type(InfoSim, analysisType);

    InfoSim = set_coupling_tolerance(InfoSim, toleranceError);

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
