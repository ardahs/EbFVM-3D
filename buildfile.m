function plan = buildfile
    % BUILDFILE Build plan for EbFVM-3D
    %   buildtool check                        run the code analyser
    %   buildtool test-unit                    run the unit tests
    %   buildtool test-regression              run the regression tests
    %   buildtool test-unit test-regression    run both unit and regression tests
    %   buildtool coverage                     run all tests and write a coverage report
    %   buildtool package                      build release/EbFVM-3D.mltbx (0.0.0)
    %   buildtool package("1.2.3")             build it with the given version
    import matlab.buildtool.Task
    import matlab.buildtool.tasks.TestTask

    plan = buildplan(localfunctions);

    plan("check") = Task(Actions = @runCodeIssues);
    plan("check").Description = "Run the code analyser";

    plan("test-unit") = TestTask("tests", Tag = "Unit");
    plan("test-unit").Description = "Run the unit tests";

    plan("test-regression") = TestTask("tests", Tag = "Regression");
    plan("test-regression").Description = "Run the regression tests";

    coverage_results = ["code-coverage/results.xml", "code-coverage/html/index.html"];
    plan("coverage") = TestTask("tests", ...
        SourceFiles = "src", ...
        CodeCoverageResults = coverage_results);
    plan("coverage").Description = "Run all tests and write a coverage report";

    plan("package").Dependencies = ["test-unit", "test-regression", "stage"];
end

function runCodeIssues(context)
    % Run codeIssues and write output
    %
    % Args:
    %     context: The buildplan context
    root_dir = context.Plan.RootFolder;

    % Run code analyser on all files in src and tests directory
    code_issues = codeIssues( ...
        fullfile(root_dir, ["src", "tests"]), ...
        CodeAnalyzerConfiguration = fullfile(root_dir, "codeAnalyzerConfiguration.json"), ...
        IncludeSubfolders = true);
    issues = code_issues.Issues;

    % Write to file
    code_issues_dir = fullfile(root_dir, "code-issues");
    if ~isfolder(code_issues_dir)
        mkdir(code_issues_dir);
    end

    fid = fopen(fullfile(code_issues_dir, "results.md"), "w");
    if fid == -1
        error("Error opening results.md");
    end
    cleanup = onCleanup(@() fclose(fid));

    writeSummaryToFile(root_dir, fid, issues);

    % Write to stdout
    writeSummaryToFile(root_dir, 1, issues);

    % Raise an error for any issue above "info" severity
    problems = issues(string(issues.Severity) ~= "info", :);
    if ~isempty(problems)
        errorStruct.message = sprintf( ...
            'Code Analyser identified %d issues above info severity.', ...
            height(problems));
        errorStruct.identifier = 'runCodeIssues:issuesFound';
        error(errorStruct);
    end
end

function writeSummaryToFile(root_dir, fid, issues)
    % Write a codeIssues summary table to a file
    %   Takes the issues table, and if issues found, iterate over them and write to file
    %
    % Args:
    %     root_dir: The root directory of the buildplan context
    %     fid: The identifier of the file to write the summary to
    %     issues: The table of issues identified by codeIssues
    arguments (Input)
        root_dir
        fid
        issues
    end

    % Write the summary header
    fprintf(fid, "# MATLAB Code Analyser Results\n\n");

    % If no issues were identified, report and exit
    if isempty(issues)
        fprintf(fid, "Code Analyser identified no issues\n");
        return
    end

    % Write the issues table
    fprintf(fid, "| Severity | Filename | Line start | Column start | Description |\n");
    fprintf(fid, "|----------|----------|------------|--------------|-------------|\n");

    for i = 1:height(issues)
        issue = issues(i, :);
        fprintf(fid, "| %s | %s | %d | %d | %s |\n", ...
            issue.Severity, ...
            issue.FullFilename.extractAfter(root_dir + filesep), ...
            issue.LineStart, ...
            issue.ColumnStart, ...
            issue.Description);
    end

    fprintf(fid, "\n");
end

function stageTask(context)
    % STAGETASK Assemble the toolbox contents in build/toolbox
    root_dir = context.Plan.RootFolder;
    staging_dir = fullfile(root_dir, "build", "toolbox");

    if isfolder(staging_dir)
        rmdir(staging_dir, "s");
    end
    mkdir(staging_dir);

    for item = ["runEbFVM.m", "src", "cases", "README.md", "LICENSE"]
        copyfile(fullfile(root_dir, item), fullfile(staging_dir, item));
    end
end

function packageTask(context, version)
    % PACKAGETASK Package the staged toolbox into release/EbFVM-3D.mltbx
    arguments
        context
        version (1, 1) string = "0.0.0"
    end

    assert(~isempty(regexp(version, '^\d+\.\d+\.\d+$', 'once')), ...
           "Version must look like 1.2.3, got ""%s"".", version);

    root_dir = context.Plan.RootFolder;
    staging_dir = fullfile(root_dir, "build", "toolbox");

    % The identifier must never change, otherwise MATLAB treats each release
    % as a different toolbox rather than an upgrade.
    identifier = "b7e2d4c1-5a93-4f0e-8c6d-2e91f3a7b058";
    opts = matlab.addons.toolbox.ToolboxOptions(staging_dir, identifier);
    opts.ToolboxName = "EbFVM-3D";
    opts.ToolboxVersion = version;
    opts.Summary = "3-D Element-based Finite Volume Method for " + ...
        "interfacial transport dynamics.";
    opts.AuthorName = "Suhaib Ardah";
    % Put the toolbox root and every folder below it on the user's path.
    path_folders = split(string(genpath(staging_dir)), pathsep);
    opts.ToolboxMatlabPath = path_folders(path_folders ~= "");
    opts.OutputFile = fullfile(root_dir, "release", "EbFVM-3D.mltbx");

    if ~isfolder(fileparts(opts.OutputFile))
        mkdir(fileparts(opts.OutputFile));
    end
    matlab.addons.toolbox.packageToolbox(opts);
end
