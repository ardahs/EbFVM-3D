classdef (TestTags = {'Regression'}) RegressionTest < matlab.unittest.TestCase
    % REGRESSIONTEST Run the benchmark cases and compare against stored references
    %   Reads the case MAT-files from the data folder in the repository root.
    %   A missing case file is downloaded from Zenodo
    %   (https://doi.org/10.5281/zenodo.19432407) first.
    %
    %   Regenerate the references with generateRegressionReferences.

    properties (Constant)
        AnalysisType = 'Isothermal'
        ToleranceError = 1
        RelTol = 1e-6
        AbsTol = 1e-12
    end

    properties (TestParameter)
        geometry = {'Dimple'}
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
            RegressionTest.downloadCaseData(geometry);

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
            folder = fullfile(RegressionTest.repoRoot(), 'data');
        end

        function downloadCaseData(geometry)
            % DOWNLOADCASEDATA Download a case MAT-file from Zenodo unless it is already in the data folder
            file = fullfile(RegressionTest.dataFolder(), [geometry '.mat']);
            if isfile(file)
                return
            end

            url = sprintf('https://zenodo.org/records/19432407/files/%s.mat?download=1', geometry);
            fprintf('Downloading %s.mat from Zenodo to %s (several GB, this can take a while)...\n', ...
                    geometry, RegressionTest.dataFolder());
            if ~isfolder(RegressionTest.dataFolder())
                mkdir(RegressionTest.dataFolder());
            end
            partialFile = [file '.part'];
            removePartial = onCleanup(@() RegressionTest.deleteIfExists(partialFile));
            websave(partialFile, url, weboptions(Timeout = 60));
            movefile(partialFile, file);
            clear removePartial
        end

        function deleteIfExists(file)
            if isfile(file)
                delete(file);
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
