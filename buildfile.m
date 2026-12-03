function plan = buildfile
    % BUILDFILE Build plan for EbFVM-3D
    %   buildtool check                        run the code analyser
    %   buildtool test-unit                    run the unit tests
    %   buildtool test-regression              run the regression tests
    %   buildtool test-unit test-regression    run both unit and regression tests
    import matlab.buildtool.Task
    import matlab.buildtool.tasks.TestTask

    plan = buildplan(localfunctions);

    plan("check") = Task(Actions = @(~)runCodeIssues);
    plan("check").Description = "Run the code analyser";

    plan("test-unit") = TestTask("tests", Tag = "Unit");
    plan("test-unit").Description = "Run the unit tests";

    plan("test-regression") = TestTask("tests", Tag = "Regression");
    plan("test-regression").Description = "Run the regression tests";
end

function runCodeIssues
    % Run codeIssues and write output

    % Run code analyser on all files in src and tests directory
    code_issues = codeIssues( ...
        ["src", "tests"],
        CodeAnalyzerConfiguration = "codeAnalyzerConfiguration.json", ...
        IncludeSubfolders = true);
    issues = code_issues.Issues;

    % Write to file
    if ~isfolder("code-issues")
        mkdir("code-issues");
    end
    fid = fopen("code-issues/results.md", "w");
    writeSummaryToFile(fid, issues);
    fclose(fid);

    % Write to stdout
    writeSummaryToFile(1, issues);

    % Raise an error, reporting the identified issues
    if ~isempty(issues)
        errorStruct.message = 'Code Analyser identified issues.';
        errorStruct.identifier = 'runCodeIssues:issuesFound';
        error(errorStruct);
    end
end

function writeSummaryToFile(fid, issues)
    % Write a codeIssues summary table to a file
    %   Takes the issues table, and if issues found, iterate over them and write to file
    %
    % Args:
    %     fid: The identifier of the file to write the summary to
    %     issues: The table of issues identified by codeIssues
    arguments (Input)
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

    root_dir = fileparts(mfilename('fullpath'));
    for i = 1:height(issues)
        issue = issues(i, :);
        fprintf(fid, "| %s | %s | %d | %d | %s |\n", ...
            issue.Severity, ...
            issue.FullFilename.extractAfter(root_dir + "/"), ...
            issue.LineStart, ...
            issue.ColumnStart, ...
            issue.Description);
    end

    fprintf(fid, "\n");
end
