classdef (TestTags = {'Regression'}) RegressionTest < matlab.unittest.TestCase
    % REGRESSIONTEST Run the benchmark cases and compare against stored references
    %   Needs the case MAT-files from https://doi.org/10.5281/zenodo.19432407
    %   in the folder named by the EBFVM_DATA_DIR environment variable, or in
    %   tests/data. Cases whose data is missing are skipped.
    %
    %   Regenerate the references with generateRegressionReferences.

    properties (Constant)
        AnalysisType = 'Isothermal'
        ToleranceError = 1
        RelTol = 1e-6
        AbsTol = 1e-12
    end

    properties (TestParameter)
        geometry = {'Dimple', 'Herringbone', 'SawTooth'}
    end

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(RegressionTest.repoRoot(), 'src'), ...
                IncludingSubfolders = true));
        end
    end

    methods (Test)
        function matchesReference(testCase, geometry)
            dataFolder = RegressionTest.dataFolder();
            testCase.assumeTrue(isfile(fullfile(dataFolder, [geometry '.mat'])), ...
                sprintf('%s.mat not found in %s. Download it from https://doi.org/10.5281/zenodo.19432407.', ...
                        geometry, dataFolder));

            referenceFile = RegressionTest.referenceFile(geometry);
            testCase.assertTrue(isfile(referenceFile), ...
                sprintf('Reference file %s not found. Run generateRegressionReferences.', referenceFile));
            expected = load(referenceFile).results;

            figures = findall(groot, 'Type', 'figure');
            testCase.addTeardown(@() close(setdiff(findall(groot, 'Type', 'figure'), figures)));
            actual = RegressionTest.runAndExtract(geometry, dataFolder);

            for name = string(fieldnames(expected))'
                testCase.verifyEqual(actual.(name), expected.(name), ...
                    'RelTol', RegressionTest.RelTol, 'AbsTol', RegressionTest.AbsTol, ...
                    sprintf('%s: %s differs from the reference.', geometry, name));
            end
        end
    end

    methods (Static)
        function results = runAndExtract(geometry, dataFolder)
            % RUNANDEXTRACT Run a case and keep only the numbers compared in the test
            InfoSim = runCase(geometry, RegressionTest.AnalysisType, ...
                              RegressionTest.ToleranceError, DataFolder = dataFolder);

            solver = InfoSim.BSModels.numericalOptions.solverStatic;
            nodes  = InfoSim.BSGridCFD.BSGridCFD_2D.nodes;
            results = struct( ...
                'Xr', solver.Xr, ...
                'Yr', solver.Yr, ...
                'Ar', solver.Ar, ...
                'Br', solver.Br, ...
                'pHydro', nodes.pHydro(:), ...
                'thetaHydro', nodes.thetaHydro(:), ...
                'H2H1', nodes.H2H1(:));
        end

        function folder = dataFolder()
            folder = getenv('EBFVM_DATA_DIR');
            if isempty(folder)
                folder = fullfile(RegressionTest.repoRoot(), 'tests', 'data');
            end
        end

        function file = referenceFile(geometry)
            file = fullfile(RegressionTest.repoRoot(), 'tests', 'reference', ...
                            sprintf('%s_%s.mat', geometry, RegressionTest.AnalysisType));
        end

        function root = repoRoot()
            root = fileparts(fileparts(mfilename('fullpath')));
        end
    end
end
