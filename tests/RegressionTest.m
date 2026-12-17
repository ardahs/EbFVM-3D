classdef (TestTags = ["Regression"]) RegressionTest < matlab.unittest.TestCase
    % REGRESSIONTEST Run the regression case and compare against the stored references
    %   Runs the coarse plain journal bearing case in data/regression with the
    %   isothermal and thermal analyses and compares the results with
    %   tests/reference.
    %
    %   Regenerate the references with generateRegressionReferences.

    properties (Constant)
        Geometry = 'PlainJournal'
        % Coupling tolerance for each analysis type
        ToleranceError = struct('Isothermal', 1, 'Thermal', 1e-3)
        RelTol = 1e-6
        AbsTol = 1e-12
    end

    properties (TestParameter)
        analysisType = {"Isothermal", "Thermal"}
    end

    methods (TestClassSetup)

        function addSourceToPath(testCase)
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(RegressionTest.repoRoot(), 'src'), ...
                IncludingSubfolders = true));
        end

    end

    methods (Test)

        function matchesReference(testCase, analysisType)
            referenceFile = RegressionTest.referenceFile(analysisType);
            testCase.assertTrue(isfile(referenceFile), ...
                sprintf( ...
                'Reference file %s not found. Run generateRegressionReferences.', ...
                referenceFile));
            expected = load(referenceFile).results;

            actual = RegressionTest.runAndExtract(analysisType);

            for name = string(fieldnames(expected))'
                testCase.verifyEqual(actual.(name), expected.(name), ...
                    'RelTol', RegressionTest.RelTol, 'AbsTol', ...
                    RegressionTest.AbsTol, ...
                    sprintf('%s: %s differs from the reference.', analysisType, name));
            end
        end

    end

    methods (Static)

        function results = runAndExtract(analysisType)
            % RUNANDEXTRACT Run the regression case and keep only the numbers compared
            % in the test
            InfoSim = runCase(RegressionTest.Geometry, analysisType, ...
                              RegressionTest.ToleranceError.(analysisType), ...
                              DataFolder = fullfile(RegressionTest.repoRoot(), ...
                              'data', 'regression'));

            solver = InfoSim.BSModels.numericalOptions.solverStatic;
            nodes  = InfoSim.BSGridCFD.BSGridCFD_2D.nodes;
            nodes3D = InfoSim.BSGridCFD.BSGridCFD_3D.nodes;
            results = struct( ...
                'Xr', solver.Xr, ...
                'Yr', solver.Yr, ...
                'Ar', solver.Ar, ...
                'Br', solver.Br, ...
                'pHydro', nodes.pHydro(:), ...
                'thetaHydro', nodes.thetaHydro(:), ...
                'H2H1', nodes.H2H1(:), ...
                'T_fluid', nodes3D.T_fluid(:), ...
                'mu', nodes3D.mu(:));
        end

        function file = referenceFile(analysisType)
            file = fullfile(RegressionTest.repoRoot(), 'tests', 'reference', ...
                            sprintf('%s_%s.mat', RegressionTest.Geometry, ...
                            analysisType));
        end

        function root = repoRoot()
            root = fileparts(fileparts(mfilename('fullpath')));
        end

    end
end
