function InfoSim = setAnalysisType(InfoSim, analysisType)
% Set analysis type
    switch lower(strtrim(analysisType))
        case 'thermal'
            InfoSim.solverType = 'Thermal';

        case 'isothermal'
            InfoSim.solverType = 'Isothermal';

        otherwise
            error('Unknown analysis type. Choose either ''Thermal'' or ''Isothermal''.');
    end
end
