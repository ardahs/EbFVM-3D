function info_sim = loadInputFile(file_name)
    % Check input file and load InfoSim structure
    %
    % Args:
    %     file_name: The name of the file containing the mesh data
    %
    % Returns:
    %     The simulation information struct

    if ~isfile(file_name)
        error(['Required input file not found: %s\n\n' ...
               'Please download the benchmark data from Zenodo:\n' ...
               'https://doi.org/10.5281/zenodo.19432407\n\n' ...
               'Then place the file in the data/publication folder in the ' ...
               'repository root, or pass the folder containing it as DataFolder.'], ...
               file_name);
    end

    s = load(file_name, 'InfoSim');

    if ~isfield(s, 'InfoSim')
        error('The file %s does not contain the variable ''InfoSim''.', file_name);
    end

    info_sim = s.InfoSim;
end
