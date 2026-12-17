function [bs_models, bs_grid_cfd_2d, bs_grid_cfd_3d] = ...
    staticJBR(bs_models, bs_grid_cfd_2d, ...
    bs_grid_cfd_3d)
    % Run the static simulation of a general rigid misaligned journal bearing

    %% Define rigid body equilibrium problem
    % External loads
    f_ext = [bs_models.modelLoads.forceX_j
             bs_models.modelLoads.forceY_j
             bs_models.modelLoads.momentX_j
             bs_models.modelLoads.momentY_j];
    % Options of the static solver
    options_rb                = nsolver_createOptions('newton-direct');
    options_rb.FinDiffRelStep = bs_models.numericalOptions.solverStatic.FinDiffRelStep;
    options_rb.MaxIter        = bs_models.numericalOptions.solverStatic.MaxIter;
    options_rb.TolFunAbs      = bs_models.numericalOptions.solverStatic.TolFun;
    options_rb.TypicalX       = bs_models.numericalOptions.solverStatic.TypicalX;
    options_rb.maxarm         = 10;
    % Create static problem
    problem_rb.options        = options_rb;
    problem_rb.x0             = [bs_models.numericalOptions.solverStatic.Xr0
                                 bs_models.numericalOptions.solverStatic.Yr0
                                 bs_models.numericalOptions.solverStatic.Ar0
                                 bs_models.numericalOptions.solverStatic.Br0];
    problem_rb.fun = @(q_t) solverInstantaneousRigidBodyEquilibrium(q_t, bs_models, ...
        bs_grid_cfd_2d, bs_grid_cfd_3d, f_ext);
    problem_rb.funJAC         = problem_rb.fun;
    problem_rb.funConstr      = @(direction, q_t) direction;

    %% STATIC SOLUTION
    q = solverRigidBody(problem_rb, options_rb, f_ext, problem_rb.x0);

    % Leave the models and grids in the state of the final solution
    [~, bs_models, bs_grid_cfd_2d, bs_grid_cfd_3d] = ...
        solverInstantaneousRigidBodyEquilibrium(q, bs_models, bs_grid_cfd_2d, ...
        bs_grid_cfd_3d, f_ext);

end

function [f, bs_models, bs_grid_cfd_2d, bs_grid_cfd_3d] = ...
    solverInstantaneousRigidBodyEquilibrium(q_t, bs_models, bs_grid_cfd_2d, ...
    bs_grid_cfd_3d, f_ext)
    % Instantaneous equilibrium equations of the rigid body solver (implicit method)

    % Set instantaneous degrees of freedom
    bs_models.numericalOptions.solverStatic.Xr = q_t(1);    % q_t(1) = Xr
    bs_models.numericalOptions.solverStatic.Yr = q_t(2);    % q_t(2) = Yr
    bs_models.numericalOptions.solverStatic.Ar = q_t(3);    % q_t(3) = Ar
    bs_models.numericalOptions.solverStatic.Br = q_t(4);    % q_t(4) = Br
    % Update kinematic of the lubricant film (geometry of the lubricant film)
    [bs_grid_cfd_2d, bs_grid_cfd_3d] = lubricantFilmThickness(bs_grid_cfd_2d, ...
        bs_grid_cfd_3d, bs_models);
    % Instantaneous hydrodynamic solver
    [bs_grid_cfd_2d, bs_grid_cfd_3d] = ...
        GRE_EbFVM(bs_models, bs_grid_cfd_2d, bs_grid_cfd_3d);
    % Calculation of the instantaneous hydrodynamic loads
    bs_models.modelBearing = Hydrodynamic_ForcesNormal(bs_models.modelBearing, ...
        bs_grid_cfd_2d);
    bs_models.modelBearing = Hydrodynamic_MomentsNormal(bs_models.modelBearing, ...
        bs_grid_cfd_2d);
    p_t_hydro = [bs_models.modelBearing.results.hydrodynamic.WX_j(1, 2); ...
                 bs_models.modelBearing.results.hydrodynamic.WY_j(1, 2); ...
                 bs_models.modelBearing.results.hydrodynamic.MX_j(1, 2); ...
                 bs_models.modelBearing.results.hydrodynamic.MY_j(1, 2)];
    % Calculate equilibrium equation
    f = (p_t_hydro + f_ext);
end

function q = solverRigidBody(problem_rb, options_rb, f_ext, q00)
    % Rigid body solver

    % Start display
    fprintf('---------------------------------------------------------------------\n');
    fprintf('   Rigid Body Solver\n');
    fprintf('---------------------------------------------------------------------\n');
    % Auxiliary variables
    solver_control_rb_max_x0     = 3;
    solver_control_rb_max_step_fd = 6;
    alpha_x0                   = 0.9;
    alpha_step_fd               = 10;
    % Rigid body equilibrium solution
    for num_x0 = 1:solver_control_rb_max_x0
        q_s0 = (alpha_x0^(num_x0 - 1)) * q00;
        for num_step_fd = 1:solver_control_rb_max_step_fd
            problem_rb.x0                     = q_s0;
            problem_rb.options.FinDiffRelStep = (alpha_step_fd^(-num_step_fd + 1)) * ...
                options_rb.FinDiffRelStep;
            problem_rb.options.TolFunAbs      = norm(f_ext) * options_rb.TolFunAbs;
            problem_rb = nsolver(problem_rb);
            q_s0 = problem_rb.output.x;
            if problem_rb.output.exitflag == 1
                q = q_s0;
                return
            end
        end
    end
    error('staticJBR:noConvergence', 'Rigid body solver failed to converge.');
end
