function InfoSim = runEbFVM(geometry, analysisType, toleranceError, options)
% *************************************************************************************************************************************************************
%   RUNEBFVM:  Run a 3D EbFVM simulation case
%
%   This function loads a predefined geometry, initialises the selected
%   analysis type, precomputes auxiliary fields, solves the problem, and
%   post-processes the results.
%
%   InfoSim = runEbFVM()                                       Dimple, Isothermal, tolerance 1
%   InfoSim = runEbFVM(geometry, analysisType, toleranceError)
%   InfoSim = runEbFVM(..., DataFolder = folder)
%
%   Inputs:
%       geometry       - 'Dimple' (default), 'Herringbone' or 'SawTooth'
%       analysisType   - 'Isothermal' (default) or 'Thermal'
%       toleranceError - convergence tolerance of the coupled iterative procedure (default 1)
%       DataFolder     - folder containing the mesh MAT-file (default: data/publication
%                        in the repository root if it exists, otherwise the current folder)
%
%   Output:
%       InfoSim - simulation structure containing model data and results
%
%   Suhaib Ardah
% *************************************************************************************************************************************************************

    arguments
        geometry       (1,1) string {mustBeMember(geometry, ["Dimple", "Herringbone", "SawTooth"])} = "Dimple"
        analysisType   (1,1) string {mustBeMember(analysisType, ["Isothermal", "Thermal"])} = "Isothermal"
        toleranceError (1,1) double {mustBePositive} = 1
        options.DataFolder {mustBeTextScalar, mustBeFolder}
    end

clc;

%% Add folders to the path
    addpath(genpath(fullfile(fileparts(mfilename('fullpath')), 'src')))

%% Run simulation
    % Pass DataFolder on only if given, so runCase's default applies otherwise
    dataOptions = namedargs2cell(options);
    InfoSim = runCase(geometry, analysisType, toleranceError, dataOptions{:}, PlotMesh = true);

%% Plot results
    PostProcessing(InfoSim);
    diary off

end % *** END FUNCTION % **************************************************************************************************************************************       
