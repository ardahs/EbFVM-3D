function plan = buildfile
    % BUILDFILE Build plan for EbFVM-3D
    %   buildtool test-unit                    run the unit tests
    %   buildtool test-regression              run the regression tests
    %   buildtool test-unit test-regression    run both
    %   buildtool package                      build release/EbFVM-3D.mltbx (0.0.0)
    %   buildtool package("1.2.3")             build it with the given version
    import matlab.buildtool.tasks.TestTask

    plan = buildplan(localfunctions);

    plan("test-unit") = TestTask("tests", Tag = "Unit");
    plan("test-unit").Description = "Run the unit tests";

    plan("test-regression") = TestTask("tests", Tag = "Regression");
    plan("test-regression").Description = "Run the regression tests";

    plan("package").Dependencies = ["test-unit", "test-regression", "stage"];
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
