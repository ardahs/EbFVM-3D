classdef (TestTags = ["Unit"]) LoadInputFileTest < matlab.unittest.TestCase
    % Unit tests for the loadInputFile function

    properties (Access = private)
        InputFile
    end

    methods (TestClassSetup)

        function addSourceToPath(testCase)
            % Make the function under test available
            test_file_dir = fileparts(fileparts(mfilename('fullpath')));
            source_file_dir = fullfile( ...
                fileparts(test_file_dir), 'src', 'preProcessing');
            testCase.applyFixture( ...
                matlab.unittest.fixtures.PathFixture(source_file_dir));
        end

    end

    methods (TestMethodSetup)

        function createInputFilePath(testCase)
            % Create a temporary directory directory and input file path before each
            % test runs
            temp_dir = testCase.applyFixture( ...
                matlab.unittest.fixtures.TemporaryFolderFixture);
            testCase.InputFile = fullfile(temp_dir.Folder, 'input.mat');
        end

    end

    methods (Test)

        function loadsInfoSimFromMatFile(testCase)
            % Check the function returns InfoSim loaded from the input file

            % Create a basic InfoSim
            InfoSim = struct('mesh', struct('coordinates', [0 0 0; 1 0 0]));

            % Save InfoSim to a file, along with an unrelated variable
            unrelated = 42;
            save(testCase.InputFile, 'InfoSim', 'unrelated');

            % Check only InfoSim is returned
            testCase.verifyEqual(loadInputFile(testCase.InputFile), InfoSim);
        end

        function reportsMissingFile(testCase)
            % Check the expected error is raised if the input file cannot be found
            import matlab.unittest.constraints.ContainsSubstring

            message = testCase.captureLoadError();
            testCase.verifyThat(message, ContainsSubstring( ...
                sprintf('Required input file not found: %s', testCase.InputFile)));
            testCase.verifyThat(message, ContainsSubstring( ...
               'Please download the benchmark data from Zenodo'));
        end

        function reportsMissingInfoSim(testCase)
            % Check the expected error is raised if the input file does not contain the
            % InfoSim variable

            % Create an input file with unrelated data only (i.e. no InfoSim)
            unrelated = 42;
            save(testCase.InputFile, 'unrelated');

            % Try to load InfoSim, check the error message is as expected
            testCase.applyFixture(matlab.unittest.fixtures.SuppressedWarningsFixture( ...
                'MATLAB:load:variableNotFound'));
            testCase.verifyEqual(testCase.captureLoadError(), sprintf( ...
                'The file %s does not contain the variable ''InfoSim''.', ...
                testCase.InputFile));
        end

    end

    methods (Access = private)

        function message = captureLoadError(testCase)
            % Call the load function with a try-catch to capture the error message, if
            % any
            try
                loadInputFile(testCase.InputFile);
            catch exception
                message = exception.message;
                return
            end
            testCase.assertFail('Expected loadInputFile to throw an error.');
        end

    end
end
