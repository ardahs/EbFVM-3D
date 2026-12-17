function [file_name, geometry_name] = selectMatFile(geometry)
    % Select MAT-file from geometry
    %
    % Args:
    %     geometry: The name of the type of mesh geometry
    %
    % Returns:
    %     - The name of the file containing the mesh data
    %     - The full name of the type of geometry

    switch lower(strtrim(geometry))
        case 'herringbone'
            file_name = 'Herringbone.mat';
            geometry_name = 'Herringbone Journal Bearing';

        case 'dimple'
            file_name = 'Dimple.mat';
            geometry_name = 'Dimple Journal Bearing';

        case 'sawtooth'
            file_name = 'SawTooth.mat';
            geometry_name = 'Sawtooth Journal Bearing';

        case 'plainjournal'
            % Small, coarse mesh used by the regression tests (data/regression)
            file_name = 'PlainJournal_Coarse.mat';
            geometry_name = 'Plain Journal Bearing (coarse regression mesh)';

        otherwise
            error(['Unknown geometry. Choose: ' ...
                   '''Herringbone'', ''Dimple'', or ''SawTooth''.']);
    end
end
