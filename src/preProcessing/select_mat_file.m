function [fileName, geometryName] = select_mat_file(geometry)
% Select MAT-file from geometry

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
