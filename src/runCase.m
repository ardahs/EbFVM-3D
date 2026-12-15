function [InfoSim] = runCase(geometry, analysisType, toleranceError, options)
% *************************************************************************************************************************************************************
%   RUNCASE:  Load and solve a 3D EbFVM simulation case without plotting the results
%             (the mesh is plotted only if PlotMesh is true)
%
%   InfoSim = runCase(geometry, analysisType, toleranceError)
%   InfoSim = runCase(..., DataFolder = folder, PlotMesh = true)
%
%   Inputs:
%       geometry       - 'Dimple', 'Herringbone' or 'SawTooth' ('PlainJournal' for the regression tests)
%       analysisType   - 'Isothermal' or 'Thermal'
%       toleranceError - convergence tolerance of the coupled iterative procedure
%       DataFolder     - folder containing the case MAT-file (default: data/publication in the repository root
%                        if it exists, otherwise the current folder)
%       PlotMesh       - plot the mesh after loading the case (default: false)
%
%   Output:
%       InfoSim - simulation structure containing model data and results
% *************************************************************************************************************************************************************

    arguments
        geometry
        analysisType
        toleranceError (1,1) double
        options.DataFolder {mustBeTextScalar, mustBeFolder} = defaultDataFolder()
        options.PlotMesh (1,1) logical = false
    end

%% Load simulation case from the data folder
    InfoSim = initialiseCase(geometry, analysisType, toleranceError, ...
                             DataFolder = options.DataFolder, PlotMesh = options.PlotMesh);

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

function folder = defaultDataFolder()
    % DEFAULTDATAFOLDER data/publication in the repository root, or the current folder if it
    % does not exist (e.g. in an installed toolbox, which does not include data/publication)
    folder = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'data', 'publication');
    if ~isfolder(folder)
        folder = pwd;
    end
end
