function [grid_cfd_nodes_3d] = ...
    EnergyFluid(grid_cfd_nodes_2d, grid_cfd_nodes_3d, bs_models, ...
    nz, bs_grid_cfd_3d)
    % Calculate diffusive and convective transport matrices of the thermal energy
    % equation

    %% Initialise pre-computation
    num_nodes            = size(grid_cfd_nodes_3d.coords, 1);
    h2_h1_grad           = zeros(num_nodes, 3);
    grid_cfd_nodes_3d.sD  = zeros(3, 3, num_nodes);
    grid_cfd_nodes_3d.sC  = zeros(num_nodes, 3);
    grid_cfd_nodes_3d.sTS = zeros(num_nodes, 1);
    grid_cfd_nodes_3d.sNS = zeros(num_nodes, 1);
    grid_cfd_nodes_3d.sT  = zeros(num_nodes, 1);

    %% Auxiliary variables
    h2_h1           = repmat(grid_cfd_nodes_2d.H2H1, nz, 1);
    v              = grid_cfd_nodes_3d.contravariantVelocity;
    gamma          = grid_cfd_nodes_3d.curvilinearShearRate;
    k              = grid_cfd_nodes_3d.k ./ bs_models.modelRheology.k_0;
    rho            = grid_cfd_nodes_3d.rho ./ bs_models.modelRheology.rho_0;
    cp             = grid_cfd_nodes_3d.cp ./ bs_models.modelRheology.cp_0;
    mu             = grid_cfd_nodes_3d.mu ./ bs_models.modelRheology.mu_0;
    h2_h1_grad(:, 1) = (bs_grid_cfd_3d.calcMatrices.grad.MM \ ...
        (bs_grid_cfd_3d.calcMatrices.grad.GX * h2_h1));
    h2_h1_grad(:, 2) = (bs_grid_cfd_3d.calcMatrices.grad.MM \ ...
        (bs_grid_cfd_3d.calcMatrices.grad.GY * h2_h1));

    %% Bearing parameters
    p_b       = bs_models.modelBearing.parametersBearing;
    speeds   = bs_models.modelSpeeds;
    rheology = bs_models.modelRheology;
    thermal  = bs_models.modelThermal;
    r_lxz     = p_b.bearingRadius / (p_b.bearingWidth / 2);
    epsilon  = p_b.radialClearance / p_b.bearingRadius;
    br       = rheology.mu_0 * (speeds.Uent^2) / rheology.k_0 / thermal.T_supply;
    pe = rheology.rho_0 * rheology.cp_0 * speeds.Uent * p_b.bearingRadius * ...
        (epsilon^2) / rheology.k_0;

    %% Construct diffusive matrix
    grid_cfd_nodes_3d.sD(1, 1, :) = k .* (epsilon.^2) .* h2_h1;
    grid_cfd_nodes_3d.sD(2, 2, :) = k .* (epsilon.^2) .* h2_h1 .* (r_lxz.^2);
    grid_cfd_nodes_3d.sD(3, 3, :) = (k ./ h2_h1) .* ...
        (1 + (epsilon.^2) .* (grid_cfd_nodes_3d.coords(:, 3).^2) .* ...
        ((h2_h1_grad(:, 1).^2) + ((r_lxz .* h2_h1_grad(:, 2)).^2)));

    %% Construct convective matrix
    % Transport Couette terms
    s_c_diag    = pe .* rho .* cp;
    s_c_offdiag = zeros(size(s_c_diag));
    % Construct the convective transport matrix
    grid_cfd_nodes_3d.sC = [v(:, 1) .* s_c_diag + v(:, 2) .* s_c_offdiag + ...
                            v(:, 3) .* s_c_offdiag, ...
                            v(:, 1) .* s_c_offdiag + v(:, 2) .* s_c_diag + ...
                            v(:, 3) .* s_c_offdiag, ...
                            v(:, 1) .* s_c_offdiag + v(:, 2) .* s_c_offdiag + ...
                            v(:, 3) .* s_c_diag];

    %% Calculate translated squeeze term
    grid_cfd_nodes_3d.sTS = zeros(num_nodes, 1);

    %% Calculate normal squeeze term
    grid_cfd_nodes_3d.sNS = zeros(num_nodes, 1);

    %% Calculate source term
    grid_cfd_nodes_3d.sT = -(br .* mu ./ (h2_h1.^3)) .* ((gamma(:, 1)).^2 + ...
        (gamma(:, 2) ./ r_lxz).^2);

end
