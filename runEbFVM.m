function info_sim = runEbFVM(geometry, analysis_type, tolerance_error, options)
    % **********************************************************************************
    %   RUNEBFVM:  Run a 3D EbFVM simulation case
    %
    %   This function loads a predefined geometry, initialises the selected
    %   analysis type, precomputes auxiliary fields, solves the problem, and
    %   post-processes the results.
    %
    %   info_sim = runEbFVM()    % Dimple, Isothermal, tolerance 1
    %   info_sim = runEbFVM(geometry, analysis_type, tolerance_error)
    %   info_sim = runEbFVM(..., DataFolder = folder)
    %
    %   Inputs:
    %       geometry        - 'Dimple' (default), 'Herringbone' or 'SawTooth'
    %       analysis_type   - 'Isothermal' (default) or 'Thermal'
    %       tolerance_error - convergence tolerance of the coupled iterative procedure
    %                         (default 1)
    %       DataFolder      - folder containing the mesh MAT-file
    %
    %   Output:
    %       info_sim - simulation structure containing model data and results
    %
    %   Suhaib Ardah
    % **********************************************************************************

    arguments
        geometry (1, 1) string {mustBeMember(geometry, ...
            ["Dimple", "Herringbone", "SawTooth"])} = "Dimple"
        analysis_type (1, 1) string {mustBeMember(analysis_type, ...
            ["Isothermal", "Thermal"])} = "Isothermal"
        tolerance_error (1, 1) double {mustBePositive} = 1
        options.DataFolder {mustBeTextScalar, mustBeFolder}
    end

    clc;

    %% Add folders to the path
    addpath(genpath(fullfile(fileparts(mfilename('fullpath')), 'src')));

    %% Run simulation
    % Pass DataFolder on only if given, so runCase's default applies otherwise
    data_options = namedargs2cell(options);
    info_sim = runCase(geometry, analysis_type, tolerance_error, data_options{:}, ...
        PlotMesh = true);

    %% Plot results
    PostProcessing(info_sim);
    diary off;

end
