function [info_sim] = runCase(geometry, analysis_type, tolerance_error, options)
    % **********************************************************************************
    %   RUNCASE:  Load and solve a 3D EbFVM simulation case without plotting the results
    %             (the mesh is plotted only if PlotMesh is true)
    %
    %   info_sim = runCase(geometry, analysis_type, tolerance_error)
    %   info_sim = runCase(..., DataFolder = folder, PlotMesh = true)
    %
    %   Inputs:
    %       geometry        - 'Dimple', 'Herringbone' or 'SawTooth' ('PlainJournal' for
    %                         the regression tests)
    %       analysis_type   - 'Isothermal' or 'Thermal'
    %       tolerance_error - convergence tolerance of the coupled iterative procedure
    %       DataFolder      - folder containing the case MAT-file (default:
    %                         data/publication in the repository root)
    %       PlotMesh        - plot the mesh after loading the case (default: false)
    %
    %   Output:
    %       info_sim - simulation structure containing model data and results
    % **********************************************************************************

    arguments
        geometry
        analysis_type
        tolerance_error (1, 1) double
        options.DataFolder {mustBeTextScalar, mustBeFolder} = ...
            fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data', 'publication')
        options.PlotMesh (1, 1) logical = false
    end

    %% Load simulation case from the data folder
    info_sim = initialiseCase(geometry, analysis_type, tolerance_error, ...
                             DataFolder = options.DataFolder, ...
                             PlotMesh = options.PlotMesh);

    %% Start simulation
    tic_simulation = tic;
    fprintf(' \n');
    fprintf(['***************************************************  ' ...
             'R U N   S I M U L A T I O N  ' ...
             '**************************************************\n']);
    fprintf('* Geometry Type       : %s\n', geometry);
    fprintf('* Analysis Type       : %s\n', analysis_type);
    fprintf(['******************************************************************' ...
             '******************************************************************\n']);
    fprintf(' \n');

    %% Precompute paramters
    info_sim = PrecomputeFields(info_sim);

    %% Initialise analysis
    info_sim = selectModeAnalysis(info_sim);

    %% End simulation
    t_elapsed = toc(tic_simulation);
    fprintf('     END SIMULATION  -  Time elapsed: %s s \n', num2str(t_elapsed));
    fprintf(['****************************************' ...
             '*************************************** \n']);

end
