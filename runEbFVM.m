function InfoSim = runEbFVM(geometry, analysisType, toleranceError)
% *************************************************************************************************************************************************************
%   RUNEBFVM:  Run a 3D EbFVM simulation case
%
%   This function loads a predefined geometry, initialises the selected
%   analysis type, precomputes auxiliary fields, solves the problem, and
%   post-processes the results.
%
%   InfoSim = runEbFVM()                                       Dimple, Isothermal, tolerance 1
%   InfoSim = runEbFVM(geometry, analysisType, toleranceError)
%
%   Inputs:
%       geometry       - 'Dimple' (default), 'Herringbone' or 'SawTooth'
%       analysisType   - 'Isothermal' (default) or 'Thermal'
%       toleranceError - convergence tolerance of the coupled iterative procedure (default 1)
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
    end

clc;

%% Add folders to the path
    addpath(genpath(fullfile(fileparts(mfilename('fullpath')), 'src')))

%% Run simulation
    InfoSim = runCase(geometry, analysisType, toleranceError, PlotMesh = true);

%% Plot results
    PostProcessing(InfoSim);
    diary off

end % *** END FUNCTION % **************************************************************************************************************************************       
