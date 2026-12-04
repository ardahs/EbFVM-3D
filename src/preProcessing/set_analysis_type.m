function InfoSim = set_analysis_type(InfoSim, analysisType)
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
