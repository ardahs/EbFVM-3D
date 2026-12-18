classdef (TestTags = ["Unit"]) GRE_lubricantTransportTest < matlab.unittest.TestCase
    % Unit tests for the GRE_lubricantTransport function
    methods (TestClassSetup)

        function addSourceToPath(testCase)
            % Make the function under test available
            test_file_dir = fileparts(fileparts(mfilename('fullpath')));
            source_file_dir = fullfile( ...
                fileparts(test_file_dir), 'src', 'modelPressure');
            testCase.applyFixture( ...
                matlab.unittest.fixtures.PathFixture(source_file_dir));
        end

    end

    methods (Test)

        function constructsTransportMatrices(testCase)
            % Check that the transport matrices are constructed as expected

            % Create a minimal BSModels
            BSModels.modelSpeeds = struct('Uj', 3, 'Ub', 1, 'Uent', 2, 'Vj', 2, 'Vb', 0);
            BSModels.modelBearing.parametersBearing.bearingRadius = 2;
            BSModels.modelBearing.parametersBearing.bearingWidth = 2;

            % Create a minimal gridCFDNodes
            gridCFDNodes.coords = [0, 0; 1, 0];
            gridCFDNodes.curvilinear.I1_bar = [3; 3];
            gridCFDNodes.curvilinear.J1_bar = [2; 2];
            gridCFDNodes.curvilinear.R1_bar = [2; 2];
            gridCFDNodes.curvilinear.R2_bar = [1; 1];
            gridCFDNodes.curvilinear.R3_bar = [4; 4];
            gridCFDNodes.H2H1 = [1; 2];
            gridCFDNodes.sD = zeros(2, 2, 2);

            gridCFDNodes_updated = GRE_lubricantTransport(BSModels, gridCFDNodes);

            % Check diffusive matrix
            sD_expected = cat(3, diag([2, 8]), diag([16, 64]));
            testCase.verifyEqual(gridCFDNodes_updated.sD, sD_expected);

            % Check convective matrix
            sC_expected = [5, 6; 10, 12];
            testCase.verifyEqual(gridCFDNodes_updated.sC, sC_expected);

            % Check translated squeeze term
            testCase.verifyEqual(gridCFDNodes_updated.sTS, zeros(2, 1));

            % Check normal squeeze term
            testCase.verifyEqual(gridCFDNodes_updated.sNS, zeros(2, 1));

            % Check temporal squeeze term
            testCase.verifyEqual(gridCFDNodes_updated.sT, zeros(2, 1));
        end

    end
end
