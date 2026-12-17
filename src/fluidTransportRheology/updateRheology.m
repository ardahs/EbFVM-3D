function [bs_grid_cfd_3d] = ...
    updateRheology(bs_models, bs_grid_cfd_2d, bs_grid_cfd_3d, property)
    % Update pressure- and temperature- dependent fluid rheology

    %% Define lubricatnt property
    switch property

        case 'viscosity'  % Viscosity
            % Houpert
            mu_0                  = bs_models.modelRheology.mu_0;
            t_inlet               = bs_models.modelThermal.T_supply;
            t                     = bs_grid_cfd_3d.nodes.T_fluid;
            p = repmat(bs_grid_cfd_2d.nodes.pHydro, ...
                       bs_grid_cfd_3d.ExtrusionNodes.ZNodesFluid, 1) .* ...
                       (bs_models.modelBearing.dimensionless.df_p);
            z                     = 0.689;
            beta                  = 0.0476;
            s0 = beta .* ((t_inlet + 273 - 138) ./ (log(mu_0) + 9.67));
            a                     = (log(mu_0) + 9.67);
            b                     = (1 + (5.1E-9) .* p).^z;
            c                     = ((t + 273 - 138) ./ (t_inlet + 273 - 138)).^(-s0);
            bs_grid_cfd_3d.nodes.mu = mu_0 .* exp(a .* (-1 + b .* c));
            % Cavitation
            bs_grid_cfd_3d.nodes.mu = bs_grid_cfd_3d.nodes.mu .* ...
                repmat(bs_grid_cfd_2d.nodes.thetaHydro, ...
                       bs_grid_cfd_3d.ExtrusionNodes.ZNodesFluid, 1);

        case 'density'  % Density
            % Dowson and Higginson
            rho_0                  = bs_models.modelRheology.rho_0;
            t_inlet                = bs_models.modelThermal.T_supply;
            t                      = bs_grid_cfd_3d.nodes.T_fluid;
            p = repmat(bs_grid_cfd_2d.nodes.pHydro, ...
                       bs_grid_cfd_3d.ExtrusionNodes.ZNodesFluid, 1) .* ...
                       (bs_models.modelBearing.dimensionless.df_p);
            epsilon                = 6.5E-4;
            bs_grid_cfd_3d.nodes.rho = rho_0 .* ...
                (1 + (0.6 * (p ./ 1E9) ./ (1 + (1.7 .* p ./ 1E9)))) .* ...
                (1 - (epsilon .* ((t + 273) - (t_inlet + 273))));

        otherwise
            error('Unkown lubricant property');
    end

end
