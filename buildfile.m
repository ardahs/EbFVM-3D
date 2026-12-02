function plan = buildfile
    % BUILDFILE Build plan for EbFVM-3D
    %   buildtool test-unit                    run the unit tests
    %   buildtool test-regression              run the regression tests
    %   buildtool test-unit test-regression    run both
    import matlab.buildtool.tasks.TestTask

    plan = buildplan(localfunctions);

    plan("test-unit") = TestTask("tests", Tag = "Unit");
    plan("test-unit").Description = "Run the unit tests";

    plan("test-regression") = TestTask("tests", Tag = "Regression");
    plan("test-regression").Description = "Run the regression tests";

    plan.DefaultTasks = "test-unit";
end
