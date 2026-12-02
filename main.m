function [InfoSim] = main()
% *************************************************************************************************************************************************************
%   MAIN:  Run a 3D EbFVM simulation case
%
%   This function loads a predefined geometry, initialises the selected
%   analysis type, precomputes auxiliary fields, solves the problem, and
%   post-processes the results.
%
%   Settings are defined locally in this script through:
%       geometry, analysisType, and toleranceError
%
%   Output:
%       InfoSim - simulation structure containing model data and results
%
%   Suhaib Ardah
% *************************************************************************************************************************************************************

clc;

%% Define simulation
    geometry       = 'Dimple';          % {'Dimple' ; 'Herringbone' ; 'SawTooth'}
    analysisType   = 'Isothermal';      % {'Isothermal' ; 'Thermal'}
    toleranceError = 1E0;

%% Add folders to the path
    addpath(genpath(fullfile(fileparts(mfilename('fullpath')), 'src')))

%% Run simulation
    InfoSim = runCase(geometry, analysisType, toleranceError);

%% Plot results
    PostProcessing(InfoSim);
    diary off

end % *** END FUNCTION % **************************************************************************************************************************************       
