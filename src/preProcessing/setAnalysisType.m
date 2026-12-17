function info_sim = setAnalysisType(info_sim, analysis_type)
    % Set analysis type
    %
    % Args:
    %     info_sim: The simulation information struct
    %     analysis_type: The type of analysis to perform
    %
    % Returns:
    %     The simulation information struct

    switch lower(strtrim(analysis_type))
        case 'thermal'
            info_sim.solverType = 'Thermal';

        case 'isothermal'
            info_sim.solverType = 'Isothermal';

        otherwise
            error( ...
                'Unknown analysis type. Choose either ''Thermal'' or ''Isothermal''.');
    end
end
