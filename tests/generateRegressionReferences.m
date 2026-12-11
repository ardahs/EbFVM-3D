function generateRegressionReferences()
    % GENERATEREGRESSIONREFERENCES Regenerate the regression test references
    %   Only run this when a change to the results is intended, and say why in
    %   the commit.

    addpath(genpath(fullfile(RegressionTest.repoRoot(), 'src')));

    for analysisType = {'Isothermal', 'Thermal'}
        results = RegressionTest.runAndExtract(analysisType{1});
        file = RegressionTest.referenceFile(analysisType{1});
        save(file, 'results');
        fprintf('Saved %s\n', file);
    end
end
