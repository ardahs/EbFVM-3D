function [bs_grid_cfd_3d] = ...
    updateCartesianFlow(bs_grid_cfd_2d, bs_grid_cfd_3d, bs_models)
    % Update local kinematic of the lubricant film in cartesian grid

    %% Auxiliary variables
    p_b     = bs_models.modelBearing.parametersBearing;
    h2_h1   = repmat(bs_grid_cfd_2d.nodes.H2H1, ...
                    bs_grid_cfd_3d.ExtrusionNodes.ZNodesFluid, 1);
    p_hydro = repmat(bs_grid_cfd_2d.nodes.pHydro, ...
                    bs_grid_cfd_3d.ExtrusionNodes.ZNodesFluid, 1);
    u_j     = bs_models.modelSpeeds.Uj;
    v_j     = bs_models.modelSpeeds.Vj;
    u_s     = bs_models.modelSpeeds.Us;
    v_s     = bs_models.modelSpeeds.Vs;

    %% Convert from dimensionless to dimensional
    coords = bs_grid_cfd_3d.nodes.coords .* ...
            [p_b.bearingRadius * ones(size(bs_grid_cfd_3d.nodes.coords, 1), 1), ...
             0.5 * p_b.bearingWidth * ones(size(bs_grid_cfd_3d.nodes.coords, 1), 1), ...
             h2_h1 .* p_b.radialClearance];

    %% Calculate gradient of hydrodynamic pressure
    p_hydro_grad(:, 1) = (bs_grid_cfd_3d.calcMatrices.grad.MM \ ...
        (bs_grid_cfd_3d.calcMatrices.grad.GX * p_hydro)) .* ...
        (bs_models.modelBearing.dimensionless.df_p / p_b.bearingRadius);
    p_hydro_grad(:, 2) = (bs_grid_cfd_3d.calcMatrices.grad.MM \ ...
        (bs_grid_cfd_3d.calcMatrices.grad.GY * p_hydro)) .* ...
        (bs_models.modelBearing.dimensionless.df_p / (p_b.bearingWidth / 2));

    %% Calculate integral terms
    [bs_grid_cfd_2d, bs_grid_cfd_3d] = GREcoeffs_Cartesian( ...
        bs_models, bs_grid_cfd_2d, bs_grid_cfd_3d);
    j  = bs_grid_cfd_3d.nodes.cartesian.J;
    i  = bs_grid_cfd_3d.nodes.cartesian.I;
    i1 = repmat(bs_grid_cfd_2d.nodes.cartesian.I1, ...
                bs_grid_cfd_3d.ExtrusionNodes.ZNodesFluid, 1);
    j1 = repmat(bs_grid_cfd_2d.nodes.cartesian.J1, ...
                bs_grid_cfd_3d.ExtrusionNodes.ZNodesFluid, 1);

    %% Calculate local lubricant flow in the Cartesian system
    % Along the x direction
    bs_grid_cfd_3d.nodes.cartesianVelocity(:, 1) = u_j + (p_hydro_grad(:, 1) .* ...
        (i - (j .* i1 ./ j1))) + (u_s .* j ./ j1);
    % Along the y direction
    bs_grid_cfd_3d.nodes.cartesianVelocity(:, 2) = v_j + (p_hydro_grad(:, 2) .* ...
        (i - (j .* i1 ./ j1))) + (v_s .* j ./ j1);
    % Along the z direction
    bs_grid_cfd_3d.nodes.cartesianVelocity(:, 3) = cartesianZVelocity(bs_models, ...
        bs_grid_cfd_2d, bs_grid_cfd_3d);

    %% Calculate local shear rate in the Cartesian system
    % Along the x direction
    bs_grid_cfd_3d.nodes.cartesianShearRate(:, 1) = (p_hydro_grad(:, 1) .* ...
        (coords(:, 3) - (i1 ./ j1)) + (u_s ./ j1)) ./ bs_grid_cfd_3d.nodes.mu;
    % Along the y direction
    bs_grid_cfd_3d.nodes.cartesianShearRate(:, 2) = (p_hydro_grad(:, 2) .* ...
        (coords(:, 3) - (i1 ./ j1)) + (v_s ./ j1)) ./ bs_grid_cfd_3d.nodes.mu;

end

function [w] = cartesianZVelocity(bs_models, bs_grid_cfd_2d, bs_grid_cfd_3d)
    % **********************************************************************************
    % Update local kinematic of the lubricant film in cartesian grid based on continuity
    % equation (z-axis)
    % **********************************************************************************

    %% Auxiliary variables
    coords_3d    = bs_grid_cfd_3d.nodes.coords;
    rho_u = bs_grid_cfd_3d.nodes.rho .* bs_grid_cfd_3d.nodes.cartesianVelocity(:, 1);
    rho_v = bs_grid_cfd_3d.nodes.rho .* bs_grid_cfd_3d.nodes.cartesianVelocity(:, 2);
    num_nodes_3d = size(coords_3d, 1);
    neighbor_map = bs_grid_cfd_3d.nodes.neighbor_map;
    z            = coords_3d(:, 3) .* ...
                  repmat(bs_grid_cfd_2d.nodes.H2H1, ...
                  bs_grid_cfd_3d.ExtrusionNodes.ZNodesFluid, 1) .* ...
                  bs_models.modelBearing.parametersBearing.radialClearance;

    %% Preallocate arrays
    rho_u_grad = zeros(num_nodes_3d, 3);
    rho_v_grad = zeros(num_nodes_3d, 3);
    w         = zeros(num_nodes_3d, 1);

    %% Calculate intermediate variables
    % Compute gradients
    rho_u_grad(:, 1) = (bs_grid_cfd_3d.calcMatrices.grad.MM \ ...
        (bs_grid_cfd_3d.calcMatrices.grad.GX * rho_u)) ./ ...
        (bs_models.modelBearing.parametersBearing.bearingRadius);
    rho_v_grad(:, 2) = (bs_grid_cfd_3d.calcMatrices.grad.MM \ ...
        (bs_grid_cfd_3d.calcMatrices.grad.GY * rho_v)) ./ ...
        (bs_models.modelBearing.parametersBearing.bearingWidth / 2);
    % Calculate dwdz
    dwdz = -rho_u_grad(:, 1) - rho_v_grad(:, 2);

    %% Calculate vertical lubricant velocity (w)
    for node_3d = 1:num_nodes_3d
        % Get x, y coordinates of the current 3D node
        x_3d = coords_3d(node_3d, 1);
        y_3d = coords_3d(node_3d, 2);

        % Create the key and find corresponding vertical neighbors in the 3D grid
        key = sprintf('%.10f_%.10f', round(x_3d, 10), round(y_3d, 10));
        if ~isKey(neighbor_map, key)
            continue
        end
        vertical_neighbors = neighbor_map(key);

        % Sort the vertical neighbors by their z-coordinate
        [~, sorted_idx] = sort(z(vertical_neighbors));
        idx             = vertical_neighbors(sorted_idx);

        % Ensure there are at least two vertical neighbors to compute dz
        if length(idx) >= 2
            % Initialize accumulators for cumulative sums
            dwdz_sum = 0;

            % Loop over the vertical neighbors
            for k = 2:length(idx)
                dz = z(idx(k)) - z(idx(k - 1));
                dwdz_current  = dwdz(idx(k));
                dwdz_previous = dwdz(idx(k - 1));

                % Calculate the velocity using cumulative sums
                if k == 2
                    w(idx(k)) = 0.5 * dz * (dwdz_previous + dwdz_current);
                else
                    dwdz_sum = dwdz_sum + dwdz_previous;
                    w(idx(k)) = 0.5 * dz * (dwdz(idx(1)) + dwdz_current + 2 * dwdz_sum);
                end
            end
        end
    end

    %% Extract velocity and exclude density
    w = w ./ bs_grid_cfd_3d.nodes.rho;

end
