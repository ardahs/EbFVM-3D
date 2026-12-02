classdef (TestTags = {'Unit'}) InitialiseCaseTest < matlab.unittest.TestCase
    % INITIALISECASETEST Unit tests for initialiseCase

    methods (TestClassSetup)
        function addSourceToPath(testCase)
            src_dir = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'src');
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture( ...
                src_dir, IncludingSubfolders = true));
        end
    end

    methods (Test)
        function unknownGeometryErrors(testCase)
            try
                initialiseCase('NotAGeometry', 'Isothermal', 1);
                testCase.verifyFail('Expected initialiseCase to error.');
            catch err
                testCase.verifySubstring(err.message, 'Unknown geometry');
            end
        end
    end
end
