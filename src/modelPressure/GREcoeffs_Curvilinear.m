function [bs_grid_cfd_2d, bs_grid_cfd_3d] = GREcoeffs_Curvilinear(bs_models, ...
    bs_grid_cfd_2d, bs_grid_cfd_3d)
    % Calaculate GRE coefficients (Generalised Reynolds Equation) in curvilinear
    % coordinates

    %% Auxiliary variables
    coords_2d    = bs_grid_cfd_2d.nodes.coords;
    coords_3d    = bs_grid_cfd_3d.nodes.coords;
    neighbor_map = bs_grid_cfd_3d.nodes.neighbor_map;
    z            = coords_3d(:, 3);
    mu           = bs_grid_cfd_3d.nodes.mu  ./ bs_models.modelRheology.mu_0;
    rho          = bs_grid_cfd_3d.nodes.rho ./ bs_models.modelRheology.rho_0;
    mu_inv       = 1 ./ mu(:);
    z_mu         = z(:) ./ mu(:);

    %% Pre-allocate variables
    num_nodes_2d = size(coords_2d, 1);
    num_nodes_3d = size(coords_3d, 1);
    j1_bar       = zeros(num_nodes_2d, 1);
    i1_bar       = zeros(num_nodes_2d, 1);
    r1_bar       = zeros(num_nodes_2d, 1);
    r2_bar       = zeros(num_nodes_2d, 1);
    r3_bar       = zeros(num_nodes_2d, 1);
    j_bar        = zeros(num_nodes_3d, 1);
    i_bar        = zeros(num_nodes_3d, 1);

    %% j1_bar and i1_bar
    for node_2d = 1:num_nodes_2d

        % Get x, y coordinates of the current 2D node
        x_2d = coords_2d(node_2d, 1);
        y_2d = coords_2d(node_2d, 2);

        % Create the key and find corresponding vertical neighbors in the 3D grid
        key = sprintf('%.10f_%.10f', round(x_2d, 10), round(y_2d, 10));
        if isKey(neighbor_map, key)
            vertical_neighbors = neighbor_map(key);
        else
            continue
        end

        % Ensure there are at least two vertical neighbors (to calculate dz)
        if length(vertical_neighbors) >= 2
            % Sort vertical neighbors based on z-coordinate
            [~, sorted_idx] = sort(z(vertical_neighbors));
            idx = vertical_neighbors(sorted_idx);

            % Compute dz
            dz = z(idx(2)) - z(idx(1));

            % Compute cumulative sums for mu and z/mu for neighbors between the first
            % and last
            mu_crop_sum   = sum(mu_inv(idx(2:end - 1)));
            z_mu_crop_sum = sum(z_mu(idx(2:end - 1)));

            % Calculate j1_bar and i1_bar
            j1_bar(node_2d) = 0.5 * dz * (mu_inv(idx(1)) + mu_inv(idx(end)) + 2 * ...
                mu_crop_sum);
            i1_bar(node_2d) = 0.5 * dz * (z_mu(idx(1)) + z_mu(idx(end)) + 2 * ...
                z_mu_crop_sum);
        end
    end

    %% j_bar and i_bar
    for node_3d = 1:num_nodes_3d

        % Get x, y coordinates of the current 3D node
        x_3d = coords_3d(node_3d, 1);
        y_3d = coords_3d(node_3d, 2);

        % Create the key and find corresponding vertical neighbors in the 3D grid
        key = sprintf('%.10f_%.10f', round(x_3d, 10), round(y_3d, 10));
        if isKey(neighbor_map, key)
            vertical_neighbors = neighbor_map(key);
        else
            continue
        end

        % Sort the vertical neighbors by their z-coordinate
        [~, sorted_idx] = sort(z(vertical_neighbors));
        idx = vertical_neighbors(sorted_idx);

        % Ensure there are at least two vertical neighbors to compute dz
        if length(idx) >= 2

            % Initialize accumulators for cumulative sums
            mu_sum = 0;
            z_mu_sum = 0;

            % Loop over the vertical neighbors, starting from the second node
            for k = 2:length(idx)

                % Compute dz between the current and previous vertical neighbor
                dz = z(idx(k)) - z(idx(k - 1));

                % Get mu for the current and previous neighbors
                mu_inv_current  = 1 / mu(idx(k));
                mu_inv_previous = 1 / mu(idx(k - 1));

                % Get z_mu for the current and previous neighbors
                z_mu_current  = z(idx(k)) / mu(idx(k));
                z_mu_previous = z(idx(k - 1)) / mu(idx(k - 1));

                % For k = 2, calculate the first j_bar and i_bar
                if k == 2
                    j_bar(idx(k)) = 0.5 * dz * (mu_inv_previous + mu_inv_current);
                    i_bar(idx(k)) = 0.5 * dz * (z_mu_previous   + z_mu_current);
                else

                    % Accumulate the sums for mu and z/mu
                    mu_sum   = mu_sum   + mu_inv_previous;
                    z_mu_sum = z_mu_sum + z_mu_previous;

                    % Compute j_bar and i_bar for k > 2 with cumulative sum
                    j_bar(idx(k)) = 0.5 * dz * (mu_inv(idx(1)) + mu_inv_current + ...
                        2 * mu_sum);
                    i_bar(idx(k)) = 0.5 * dz * (z_mu(idx(1)) + z_mu_current + 2 * ...
                        z_mu_sum);
                end
            end
        end
    end

    %% r1_bar, r2_bar and r3_bar
    % Calculate modified rho-weighted j_bar and i_bar values
    rho_j_bar = rho(:) .* j_bar;
    rho_i_bar = rho(:) .* i_bar;

    % r1_bar, r2_bar and r3_bar computation (Optimized)
    for node_2d = 1:num_nodes_2d

        % Get x, y coordinates of the current 2D node
        x_2d = coords_2d(node_2d, 1);
        y_2d = coords_2d(node_2d, 2);

        % Create the key and find corresponding vertical neighbors in the 3D grid
        key = sprintf('%.10f_%.10f', round(x_2d, 10), round(y_2d, 10));
        if isKey(neighbor_map, key)
            vertical_neighbors = neighbor_map(key);
        else
            continue
        end

        % Sort the vertical neighbors by their z-coordinate
        [~, sorted_idx] = sort(z(vertical_neighbors));
        idx = vertical_neighbors(sorted_idx);

        % Ensure there are at least two vertical neighbors to compute dz
        if length(idx) >= 2

            % Compute dz as the difference between the first two z-coordinates
            dz = z(idx(2)) - z(idx(1));

            % Calculate r1_bar, r2_bar, and r3_bar
            r1_bar(node_2d) = 0.5 * dz * (rho_j_bar(idx(1)) + rho_j_bar(idx(end)) + ...
                2 * sum(rho_j_bar(idx(2:end - 1))));
            r2_bar(node_2d) = 0.5 * dz * (rho_i_bar(idx(1)) + rho_i_bar(idx(end)) + ...
                2 * sum(rho_i_bar(idx(2:end - 1))));
            r3_bar(node_2d) = 0.5 * dz * (rho(idx(1)) + rho(idx(end)) + 2 * ...
                sum(rho(idx(2:end - 1))));
        end
    end

    %% Update solutions
    bs_grid_cfd_3d.nodes.curvilinear.I_bar  = i_bar;
    bs_grid_cfd_3d.nodes.curvilinear.J_bar  = j_bar;
    bs_grid_cfd_2d.nodes.curvilinear.J1_bar = j1_bar;
    bs_grid_cfd_2d.nodes.curvilinear.I1_bar = i1_bar;
    bs_grid_cfd_2d.nodes.curvilinear.R1_bar = r1_bar;
    bs_grid_cfd_2d.nodes.curvilinear.R2_bar = r2_bar;
    bs_grid_cfd_2d.nodes.curvilinear.R3_bar = r3_bar;

end
