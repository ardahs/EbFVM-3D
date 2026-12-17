function [grid_cfd_nodes] = GRE_lubricantTransport(bs_models, grid_cfd_nodes)
    % Construct the diffusive and convective transport matrices

    %% Auxiliary variables
    v1       = zeros(size(grid_cfd_nodes.coords, 1), 2);
    v2       = zeros(size(grid_cfd_nodes.coords, 1), 2);
    u_jr_bar = bs_models.modelSpeeds.Uj / bs_models.modelSpeeds.Uent;
    v_jr_bar = bs_models.modelSpeeds.Vj / bs_models.modelSpeeds.Uent;
    u_br_bar = bs_models.modelSpeeds.Ub / bs_models.modelSpeeds.Uent;
    v_br_bar = bs_models.modelSpeeds.Vb / bs_models.modelSpeeds.Uent;
    v1(:, 1)  = u_br_bar;
    v1(:, 2)  = v_br_bar;
    v2(:, 1)  = u_jr_bar;
    v2(:, 2)  = v_jr_bar;
    u_e       = (v2(:, 1) + v1(:, 1)) ./ 2;
    v_e       = (v2(:, 2) + v1(:, 2)) ./ 2;

    %% Bearing parameters
    r_lxz = bs_models.modelBearing.parametersBearing.bearingRadius / ...
        (bs_models.modelBearing.parametersBearing.bearingWidth / 2);

    %% Construct diffusive matrix (transport Poiseuille term)
    epsilon = (grid_cfd_nodes.curvilinear.I1_bar .* ...
        grid_cfd_nodes.curvilinear.R1_bar ./ ...
        grid_cfd_nodes.curvilinear.J1_bar) - grid_cfd_nodes.curvilinear.R2_bar;
    grid_cfd_nodes.sD(1, 1, :) =             ((grid_cfd_nodes.H2H1.^3) .* epsilon);
    grid_cfd_nodes.sD(2, 2, :) = (r_lxz^2) .* ((grid_cfd_nodes.H2H1.^3) .* epsilon);

    %% Construct convective matrix (transport Couette term)
    rho_e_star = 2 .* grid_cfd_nodes.curvilinear.R1_bar ./ ...
        grid_cfd_nodes.curvilinear.J1_bar;
    rho_1_star = grid_cfd_nodes.curvilinear.R3_bar - rho_e_star;

    s_c11  = (grid_cfd_nodes.H2H1) .* ((rho_e_star) + (rho_1_star .* v2(:, 1) ./ u_e));
    s_c12  = 0;
    s_c22 = (r_lxz) .* (grid_cfd_nodes.H2H1) .* ((rho_e_star) + ...
        (rho_1_star .* v2(:, 2) ./ v_e));
    s_c21  = 0;
    v     = ((v2 + v1) / 2);

    s_cr11 = 0;
    s_cr12 = 0;
    s_cr22 = 0;
    s_cr21 = 0;
    v_r    = ((v2 - v1) / 2);

    s_c22(isnan(s_c22)) = 0;

    grid_cfd_nodes.sC = ([(v(:, 1) .* s_c11 + v(:, 2) .* s_c21), ...
                          (v(:, 1) .* s_c12 + v(:, 2) .* s_c22)] + ....
                       [(v_r(:, 1) .* s_cr11 + v_r(:, 2) .* s_cr21), ...
                        (v_r(:, 1) .* s_cr12 + v_r(:, 2) .* s_cr22)]);

    %% Calculate translated squeeze term
    grid_cfd_nodes.sTS = zeros(size(grid_cfd_nodes.coords, 1), 1);

    %% Calculate normal squeeze term
    grid_cfd_nodes.sNS = zeros(size(grid_cfd_nodes.coords, 1), 1);

    %% Calculate temporal term
    grid_cfd_nodes.sT = zeros(size(grid_cfd_nodes.coords, 1), 1);

end
