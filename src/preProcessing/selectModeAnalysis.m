function [info_sim] = selectModeAnalysis(info_sim)
    % Initialise main lubrication solvers (Isothermal / Thermal)

    %% Auxiliary variables
    bs_models      = info_sim.BSModels;
    bs_grid_cfd_2d = info_sim.BSGridCFD.BSGridCFD_2D;
    bs_grid_cfd_3d = info_sim.BSGridCFD.BSGridCFD_3D;

    %% Main solver
    switch info_sim.solverType
        case 'Isothermal'
            epsilon   = 1e-30;
            num_iter  = 0;
            max_error = bs_models.numericalOptions.solverCoupling.toleranceError + 10;
            while (max_error > ...
                    bs_models.numericalOptions.solverCoupling.toleranceError) && ...
                  (num_iter < ...
                    bs_models.numericalOptions.solverCoupling.maximumIterations)
                % Auxiliary variables
                num_iter    = num_iter + 1;
                p_hydro_old = bs_grid_cfd_2d.nodes.pHydro(:);
                mu_old      = bs_grid_cfd_3d.nodes.mu(:);
                rho_old     = bs_grid_cfd_3d.nodes.rho(:);
                % Update integral coefficients
                [bs_grid_cfd_2d, bs_grid_cfd_3d] = GREcoeffs_Curvilinear(bs_models, ...
                    bs_grid_cfd_2d, bs_grid_cfd_3d);
                % Hydrodynamic solver
                [bs_models, bs_grid_cfd_2d, bs_grid_cfd_3d] = ...
                    staticJBR(bs_models, bs_grid_cfd_2d, bs_grid_cfd_3d);
                % Update density
                bs_grid_cfd_3d = updateRheology(bs_models, bs_grid_cfd_2d, ...
                    bs_grid_cfd_3d, 'density');
                % Update viscosity
                bs_grid_cfd_3d = updateRheology(bs_models, bs_grid_cfd_2d, ...
                    bs_grid_cfd_3d, 'viscosity');
                % Update solutions
                p_hydro = bs_grid_cfd_2d.nodes.pHydro(:);
                mu      = bs_grid_cfd_3d.nodes.mu(:);
                rho     = bs_grid_cfd_3d.nodes.rho(:);
                % Compute error
                error_p_hydro = ((norm(p_hydro - p_hydro_old)) * ...
                    ((norm(p_hydro)) / ((norm(p_hydro) + epsilon)^2)));
                error_mu = ((norm(mu - mu_old)) * ((norm(mu)) / ...
                    ((norm(mu) + epsilon)^2)));
                error_rho = ((norm(rho - rho_old)) * ((norm(rho)) / ...
                    ((norm(rho) + epsilon)^2)));
                max_error = error_p_hydro + error_mu + error_rho;
                % Update initial displacement
                bs_models.numericalOptions.solverStatic.Xr0 = ...
                    bs_models.numericalOptions.solverStatic.Xr;
                bs_models.numericalOptions.solverStatic.Yr0 = ...
                    bs_models.numericalOptions.solverStatic.Yr;
                bs_models.numericalOptions.solverStatic.Ar0 = ...
                    bs_models.numericalOptions.solverStatic.Ar;
                bs_models.numericalOptions.solverStatic.Br0 = ...
                    bs_models.numericalOptions.solverStatic.Br;
                % Display results
                fprintf('Iteration \t\t Norm of Error \n');
                fprintf('   %-d\t\t          %-4.3e \n', num_iter, max_error);
                fprintf('\n');
            end

        case 'Thermal'
            epsilon   = 1e-30;
            num_iter  = 0;
            max_error = bs_models.numericalOptions.solverCoupling.toleranceError + 10;
            while (max_error > ...
                    bs_models.numericalOptions.solverCoupling.toleranceError) && ...
                  (num_iter < ...
                    bs_models.numericalOptions.solverCoupling.maximumIterations)
                % Auxiliary variables
                num_iter       = num_iter + 1;
                p_hydro_old    = bs_grid_cfd_2d.nodes.pHydro(:);
                temp_hydro_old = bs_grid_cfd_3d.nodes.T_fluid(:);
                mu_old         = bs_grid_cfd_3d.nodes.mu(:);
                rho_old        = bs_grid_cfd_3d.nodes.rho(:);
                % Update integral coefficients
                [bs_grid_cfd_2d, bs_grid_cfd_3d] = GREcoeffs_Curvilinear(bs_models, ...
                    bs_grid_cfd_2d, bs_grid_cfd_3d);
                % Hydrodynamic solver
                [bs_models, bs_grid_cfd_2d, bs_grid_cfd_3d] = ...
                    staticJBR(bs_models, bs_grid_cfd_2d, bs_grid_cfd_3d);
                % Start display
                fprintf(['-----------------------------------' ...
                         '---------------------------------- \n']);
                fprintf('   Thermal Solver \n');
                fprintf(['-----------------------------------' ...
                         '---------------------------------- \n']);
                % Update density
                bs_grid_cfd_3d = updateRheology(bs_models, bs_grid_cfd_2d, ...
                    bs_grid_cfd_3d, 'density');
                % Update viscosity
                bs_grid_cfd_3d = updateRheology(bs_models, bs_grid_cfd_2d, ...
                    bs_grid_cfd_3d, 'viscosity');
                % Thermal solver
                [bs_grid_cfd_2d, bs_grid_cfd_3d] = ...
                    Energy_EbFVM(bs_models, bs_grid_cfd_2d, bs_grid_cfd_3d);
                % Update solutions
                p_hydro    = bs_grid_cfd_2d.nodes.pHydro(:);
                temp_hydro = bs_grid_cfd_3d.nodes.T_fluid(:);
                mu         = bs_grid_cfd_3d.nodes.mu(:);
                rho        = bs_grid_cfd_3d.nodes.rho(:);
                % Compute error
                error_p_hydro = ((norm(p_hydro - p_hydro_old)) * ...
                    ((norm(p_hydro)) / ((norm(p_hydro) + epsilon)^2)));
                error_temp_hydro = ((norm(temp_hydro - temp_hydro_old)) * ...
                    ((norm(temp_hydro)) / ((norm(temp_hydro) + epsilon)^2)));
                error_mu = ((norm(mu - mu_old)) * ((norm(mu)) / ...
                    ((norm(mu) + epsilon)^2)));
                error_rho = ((norm(rho - rho_old)) * ((norm(rho)) / ...
                    ((norm(rho) + epsilon)^2)));
                max_error = error_p_hydro + error_temp_hydro + error_mu + error_rho;
                % Update initial displacement
                bs_models.numericalOptions.solverStatic.Xr0 = ...
                    bs_models.numericalOptions.solverStatic.Xr;
                bs_models.numericalOptions.solverStatic.Yr0 = ...
                    bs_models.numericalOptions.solverStatic.Yr;
                bs_models.numericalOptions.solverStatic.Ar0 = ...
                    bs_models.numericalOptions.solverStatic.Ar;
                bs_models.numericalOptions.solverStatic.Br0 = ...
                    bs_models.numericalOptions.solverStatic.Br;
                % Display results
                fprintf('Iteration \t\t Max temp \t\t Norm of THL \n');
                fprintf('   %-d\t\t\t %-6.3f\t\t  %-4.3e \n', num_iter, ...
                    max(temp_hydro), max_error);
                fprintf('\n');
            end

        otherwise
            error('Unkown analysis type');
    end

    %% Update solutions
    info_sim.BSModels               = bs_models;
    info_sim.BSGridCFD.BSGridCFD_2D = bs_grid_cfd_2d;
    info_sim.BSGridCFD.BSGridCFD_3D = bs_grid_cfd_3d;

end
