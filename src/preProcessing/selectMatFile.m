function [fileName, geometryName] = selectMatFile(geometry)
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
            fileName = 'Herringbone.mat';
            geometryName = 'Herringbone Journal Bearing';

        case 'dimple'
            fileName = 'Dimple.mat';
            geometryName = 'Dimple Journal Bearing';

        case 'sawtooth'
            fileName = 'SawTooth.mat';
            geometryName = 'Sawtooth Journal Bearing';

        otherwise
            error('Unknown geometry. Choose: ''Herringbone'', ''Dimple'', or ''SawTooth''.');
    end
end
