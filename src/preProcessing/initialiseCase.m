function InfoSim = initialiseCase(geometry, analysisType, toleranceError, options)
    % Load a saved simulation case and initialise the requested analysis settings
    %
    % Args:
    %     geometry: The name of the type of mesh geometry
    %     analysisType: The type of analysis to perform
    %     toleranceError: The numerical error tolerance
    %     DataFolder: Folder containing the case MAT-file (default: the current folder)
    %     PlotMesh: Plot the mesh after loading it (default: false)
    %
    % Returns:
    %     The simulation information struct

    arguments
        geometry
        analysisType
        toleranceError
        options.DataFolder {mustBeTextScalar} = pwd
        options.PlotMesh (1, 1) logical = false
    end

    [fileName, geometryName] = selectMatFile(geometry);
    filePath = fullfile(options.DataFolder, fileName);

    fprintf('\n');
    fprintf(['***************************************************  ' ...
             'L O A D   S I M U L A T I O N  ' ...
             '*************************************************\n']);
    fprintf('* Geometry Type       : %s\n', geometryName);
    fprintf('* Analysis Type       : %s\n', analysisType);
    fprintf('* Source File         : %s\n', filePath);
    fprintf('* Status              : Loading simulation data...\n');
    fprintf(['******************************************************************' ...
             '******************************************************************\n']);
    fprintf('\n');

    InfoSim = loadInputFile(filePath);

    if options.PlotMesh
        plotMesh(InfoSim, geometryName);
    end

    InfoSim = setAnalysisType(InfoSim, analysisType);

    InfoSim = setCouplingTolerance(InfoSim, toleranceError);

    %% Display successful loading message
    fprintf('\n');
    fprintf(['************************************************  ' ...
             'L O A D I N G   C O M P L E T E D  ' ...
             '************************************************\n']);
    fprintf('* Geometry Type       : %s\n', geometryName);
    fprintf('* Analysis Type       : %s\n', InfoSim.solverType);
    fprintf('* Source File         : %s\n', filePath);
    fprintf('* Tolerance Error     : %.3e\n', ...
        InfoSim.BSModels.numericalOptions.solverCoupling.toleranceError);
    fprintf('* Status              : Simulation data loaded successfully.\n');
    fprintf(['******************************************************************' ...
             '******************************************************************\n']);
    fprintf('\n');

end
