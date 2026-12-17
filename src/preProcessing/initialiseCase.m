function info_sim = initialiseCase(geometry, analysis_type, tolerance_error, options)
    % Load a saved simulation case and initialise the requested analysis settings
    %
    % Args:
    %     geometry: The name of the type of mesh geometry
    %     analysis_type: The type of analysis to perform
    %     tolerance_error: The numerical error tolerance
    %     DataFolder: Folder containing the case MAT-file (default: the current folder)
    %     PlotMesh: Plot the mesh after loading it (default: false)
    %
    % Returns:
    %     The simulation information struct

    arguments
        geometry
        analysis_type
        tolerance_error
        options.DataFolder {mustBeTextScalar} = pwd
        options.PlotMesh (1, 1) logical = false
    end

    [file_name, geometry_name] = selectMatFile(geometry);
    file_path = fullfile(options.DataFolder, file_name);

    fprintf('\n');
    fprintf(['***************************************************  ' ...
             'L O A D   S I M U L A T I O N  ' ...
             '*************************************************\n']);
    fprintf('* Geometry Type       : %s\n', geometry_name);
    fprintf('* Analysis Type       : %s\n', analysis_type);
    fprintf('* Source File         : %s\n', file_path);
    fprintf('* Status              : Loading simulation data...\n');
    fprintf(['******************************************************************' ...
             '******************************************************************\n']);
    fprintf('\n');

    info_sim = loadInputFile(file_path);

    if options.PlotMesh
        plotMesh(info_sim, geometry_name);
    end

    info_sim = setAnalysisType(info_sim, analysis_type);

    info_sim = setCouplingTolerance(info_sim, tolerance_error);

    %% Display successful loading message
    fprintf('\n');
    fprintf(['************************************************  ' ...
             'L O A D I N G   C O M P L E T E D  ' ...
             '************************************************\n']);
    fprintf('* Geometry Type       : %s\n', geometry_name);
    fprintf('* Analysis Type       : %s\n', info_sim.solverType);
    fprintf('* Source File         : %s\n', file_path);
    fprintf('* Tolerance Error     : %.3e\n', ...
        info_sim.BSModels.numericalOptions.solverCoupling.toleranceError);
    fprintf('* Status              : Simulation data loaded successfully.\n');
    fprintf(['******************************************************************' ...
             '******************************************************************\n']);
    fprintf('\n');

end
