function generateRegressionReferences(geometries)
    % GENERATEREGRESSIONREFERENCES Regenerate the regression test references
    %   generateRegressionReferences()                 the tested case (Dimple)
    %   generateRegressionReferences({'Dimple'})       only the given cases
    %
    %   Only run this when a change to the results is intended, and say why in
    %   the commit. The case data is read from the data folder in the repository
    %   root, and downloaded from Zenodo first if it is missing.
    arguments
        geometries cell = {'Dimple'}
    end

    root = RegressionTest.repoRoot();
    addpath(genpath(fullfile(root, 'src')));
    dataFolder = RegressionTest.dataFolder();

    for k = 1:numel(geometries)
        geometry = geometries{k};
        RegressionTest.downloadCaseData(geometry);
        results = RegressionTest.runAndExtract(geometry, dataFolder);
        file = RegressionTest.referenceFile(geometry);
        if ~isfolder(fileparts(file))
            mkdir(fileparts(file));
        end
        save(file, 'results');
        fprintf('Saved %s\n', file);
    end
end
