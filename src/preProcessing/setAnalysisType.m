function InfoSim = setAnalysisType(InfoSim, analysisType)
    % Set analysis type
    %
    % Args:
    %     InfoSim: The simulation information struct
    %     analysisType: The type of analysis to perform
    %
    % Returns:
    %     The simulation information struct

    switch lower(strtrim(analysisType))
        case 'thermal'
            InfoSim.solverType = 'Thermal';

        case 'isothermal'
            InfoSim.solverType = 'Isothermal';

        otherwise
            error( ...
                'Unknown analysis type. Choose either ''Thermal'' or ''Isothermal''.');
    end
end
