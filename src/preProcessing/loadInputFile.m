function InfoSim = loadInputFile(fileName)
    % Check input file and load InfoSim structure
    %
    % Args:
    %     fileName: The name of the file containing the mesh data
    %
    % Returns:
    %     The simulation information struct

    if ~isfile(fileName)
        error(['Required input file not found: %s\n\n' ...
               'Please download the benchmark data from Zenodo:\n' ...
               'https://doi.org/10.5281/zenodo.19432407\n\n' ...
               'Then place the file in the data/publication folder ' ...
               'in the repository root,\n' ...
               'or pass the folder containing it as DataFolder.'], fileName);
    end

    S = load(fileName, 'InfoSim');

    if ~isfield(S, 'InfoSim')
        error('The file %s does not contain the variable ''InfoSim''.', fileName);
    end

    InfoSim = S.InfoSim;
end
