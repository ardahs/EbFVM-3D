classdef (TestTags = ["Regression"]) RegressionTest < matlab.unittest.TestCase
    % REGRESSIONTEST Run the regression case and compare against the stored references
    %   Runs the coarse plain journal bearing case in data/regression with the
    %   isothermal and thermal analyses and compares the results with
    %   tests/reference.
    %
    %   Regenerate the references with generateRegressionReferences.

    properties (Constant)
        geometry = 'PlainJournal'
        % Coupling tolerance for each analysis type
        tolerance_error = struct('Isothermal', 1, 'Thermal', 1e-3)
        rel_tol = 1e-6
        abs_tol = 1e-12
    end

    properties (TestParameter)
        analysis_type = {"Isothermal", "Thermal"}
    end

    methods (TestClassSetup)

        function addSourceToPath(test_case)
            test_case.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                fullfile(RegressionTest.repoRoot(), 'src'), ...
                IncludingSubfolders = true));
        end

    end

    methods (Test)

        function matchesReference(test_case, analysis_type)
            reference_file = RegressionTest.referenceFile(analysis_type);
            test_case.assertTrue(isfile(reference_file), ...
                sprintf( ...
                'Reference file %s not found. Run generateRegressionReferences.', ...
                reference_file));
            expected = load(reference_file).results;

            actual = RegressionTest.runAndExtract(analysis_type);

            for name = string(fieldnames(expected))'
                test_case.verifyEqual(actual.(name), expected.(name), ...
                    'RelTol', RegressionTest.rel_tol, 'AbsTol', ...
                    RegressionTest.abs_tol, ...
                    sprintf('%s: %s differs from the reference.', analysis_type, name));
            end
        end

    end

    methods (Static)

        function results = runAndExtract(analysis_type)
            % RUNANDEXTRACT Run the regression case and keep only the numbers compared
            % in the test
            info_sim = runCase(RegressionTest.geometry, analysis_type, ...
                              RegressionTest.tolerance_error.(analysis_type), ...
                              DataFolder = fullfile(RegressionTest.repoRoot(), ...
                              'data', 'regression'));

            solver = info_sim.BSModels.numericalOptions.solverStatic;
            nodes  = info_sim.BSGridCFD.BSGridCFD_2D.nodes;
            nodes_3d = info_sim.BSGridCFD.BSGridCFD_3D.nodes;
            results = struct( ...
                'Xr', solver.Xr, ...
                'Yr', solver.Yr, ...
                'Ar', solver.Ar, ...
                'Br', solver.Br, ...
                'pHydro', nodes.pHydro(:), ...
                'thetaHydro', nodes.thetaHydro(:), ...
                'H2H1', nodes.H2H1(:), ...
                'T_fluid', nodes_3d.T_fluid(:), ...
                'mu', nodes_3d.mu(:));
        end

        function file = referenceFile(analysis_type)
            file = fullfile(RegressionTest.repoRoot(), 'tests', 'reference', ...
                            sprintf('%s_%s.mat', RegressionTest.geometry, ...
                            analysis_type));
        end

        function root = repoRoot()
            root = fileparts(fileparts(mfilename('fullpath')));
        end

    end
end
