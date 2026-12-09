function [InfoSim] = runCase(geometry, analysisType, toleranceError, options)
% *************************************************************************************************************************************************************
%   RUNCASE:  Load and solve a 3D EbFVM simulation case without plotting the results
%             (the mesh is plotted only if PlotMesh is true)
%
%   InfoSim = runCase(geometry, analysisType, toleranceError)
%   InfoSim = runCase(..., DataFolder = folder, PlotMesh = true)
%
%   Inputs:
%       geometry       - 'Dimple', 'Herringbone' or 'SawTooth'
%       analysisType   - 'Isothermal' or 'Thermal'
%       toleranceError - convergence tolerance of the coupled iterative procedure
%       DataFolder     - folder containing the case MAT-file (default: the data folder in the repository root)
%       PlotMesh       - plot the mesh after loading the case (default: false)
%
%   Output:
%       InfoSim - simulation structure containing model data and results
% *************************************************************************************************************************************************************

    arguments
        geometry
        analysisType
        toleranceError (1,1) double
        options.DataFolder {mustBeTextScalar, mustBeFolder} = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data')
        options.PlotMesh (1,1) logical = false
    end

%% Load simulation case from the data folder
    originalFolder = cd(options.DataFolder);
    restoreFolder  = onCleanup(@() cd(originalFolder));
    InfoSim = initialiseCase(geometry, analysisType, toleranceError, PlotMesh = options.PlotMesh);
    clear restoreFolder

%% Start simulation
    ticSimulation = tic;
    fprintf(' \n');
    fprintf('***************************************************  R U N   S I M U L A T I O N  **************************************************\n');
    fprintf('* Geometry Type       : %s\n', geometry);
    fprintf('* Analysis Type       : %s\n', analysisType);
    fprintf('************************************************************************************************************************************\n');
    fprintf(' \n');

%% Precompute paramters
    InfoSim = PrecomputeFields(InfoSim);

%% Initialise analysis
    InfoSim = selectModeAnalysis(InfoSim);

%% End simulation
    tElapsed = toc(ticSimulation);
    fprintf('     END SIMULATION  -  Time elapsed: %s s \n', num2str(tElapsed));
    fprintf('******************************************************************************* \n');

end % *** END FUNCTION % **************************************************************************************************************************************
