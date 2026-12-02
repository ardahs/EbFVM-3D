function generateRegressionReferences(geometries)
    % GENERATEREGRESSIONREFERENCES Regenerate the regression test references
    %   generateRegressionReferences()                 all benchmark cases
    %   generateRegressionReferences({'Dimple'})       only the given cases
    %
    %   Only run this when a change to the results is intended, and say why in
    %   the commit. The case data is read from the same folder as RegressionTest.
    arguments
        geometries cell = {'Dimple', 'Herringbone', 'SawTooth'}
    end

    root = RegressionTest.repoRoot();
    addpath(genpath(fullfile(root, 'src')));
    dataFolder = RegressionTest.dataFolder();

    for k = 1:numel(geometries)
        geometry = geometries{k};
        results = RegressionTest.runAndExtract(geometry, dataFolder); %#ok<NASGU>
        file = RegressionTest.referenceFile(geometry);
        if ~isfolder(fileparts(file))
            mkdir(fileparts(file));
        end
        save(file, 'results');
        fprintf('Saved %s\n', file);
    end
end
