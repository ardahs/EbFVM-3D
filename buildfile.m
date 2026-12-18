function plan = buildfile
    % BUILDFILE Build plan for EbFVM-3D
    %   buildtool check                        run the code analyser
    %   buildtool test-unit                    run the unit tests
    %   buildtool test-regression              run the regression tests
    %   buildtool test-unit test-regression    run both unit and regression tests
    %   buildtool coverage                     run all tests and write a coverage report
    import matlab.buildtool.Task
    import matlab.buildtool.tasks.TestTask

    plan = buildplan();

    plan("check") = Task(Actions = @runCodeIssues);
    plan("check").Description = "Run the code analyser";

    plan("test-unit") = TestTask("tests", Tag = "Unit");
    plan("test-unit").Description = "Run the unit tests";

    plan("test-regression") = TestTask("tests", Tag = "Regression");
    plan("test-regression").Description = "Run the regression tests";

    plan("coverage") = TestTask("tests", ...
        SourceFiles = "src", ...
        CodeCoverageResults = [ ...
            "code-coverage/results.xml", ...
            "code-coverage/html/index.html"]);
    plan("coverage").Description = "Run all tests and write a coverage report";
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
