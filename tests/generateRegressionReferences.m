function generateRegressionReferences()
    % GENERATEREGRESSIONREFERENCES Regenerate the regression test references
    %   Only run this when a change to the results is intended, and say why in
    %   the commit.

    addpath(genpath(fullfile(RegressionTest.repoRoot(), 'src')));

    for analysis_type = ["Isothermal", "Thermal"]
        results = RegressionTest.runAndExtract(analysis_type{1});
        file = RegressionTest.referenceFile(analysis_type{1});
        save(file, 'results');
        fprintf('Saved %s\n', file);
    end
end
