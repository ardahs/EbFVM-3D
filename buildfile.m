function plan = buildfile
    % BUILDFILE Build plan for EbFVM-3D
    %   buildtool test-regression    run the regression tests
    import matlab.buildtool.tasks.TestTask

    plan = buildplan(localfunctions);

    plan("test-regression") = TestTask("tests", Tag = "Regression");
    plan("test-regression").Description = "Run the regression tests";
end
