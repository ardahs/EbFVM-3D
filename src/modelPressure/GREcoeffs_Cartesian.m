function [bs_grid_cfd_2d, bs_grid_cfd_3d] = ...
    GREcoeffs_Cartesian(bs_models, bs_grid_cfd_2d, ...
    bs_grid_cfd_3d)
    % Calaculate GRE coefficients (Generalised Reynolds Equation) in cartesian
    % coordinates

    %% Auxiliary variables
    coords_2d    = bs_grid_cfd_2d.nodes.coords;
    coords_3d    = bs_grid_cfd_3d.nodes.coords;
    num_nodes_2d = size(coords_2d, 1);
    num_nodes_3d = size(coords_3d, 1);
    neighbor_map = bs_grid_cfd_3d.nodes.neighbor_map;
    z            = coords_3d(:, 3) .* ...
                   repmat(bs_grid_cfd_2d.nodes.H2H1, ...
                          bs_grid_cfd_3d.ExtrusionNodes.ZNodesFluid, 1) .* ...
                   bs_models.modelBearing.parametersBearing.radialClearance;
    mu           = bs_grid_cfd_3d.nodes.mu;
    rho          = bs_grid_cfd_3d.nodes.rho;
    mu_inv       = 1 ./ mu(:);
    z_mu         = z(:) ./ mu(:);

    %% Preallocate arrays
    j1 = zeros(num_nodes_2d, 1);
    i1 = zeros(num_nodes_2d, 1);
    r1 = zeros(num_nodes_2d, 1);
    r2 = zeros(num_nodes_2d, 1);
    r3 = zeros(num_nodes_2d, 1);
    j  = zeros(num_nodes_3d, 1);
    i  = zeros(num_nodes_3d, 1);

    %% J1 and I1
    for node_2d = 1:num_nodes_2d  % Parallelize this loop if possible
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
            idx             = vertical_neighbors(sorted_idx);

            % Compute dz
            dz = z(idx(2)) - z(idx(1));

            % Compute cumulative sums for mu and z/mu for neighbors between the first
            % and last
            mu_crop_sum   = sum(mu_inv(idx(2:end - 1)));
            z_mu_crop_sum = sum(z_mu(idx(2:end - 1)));

            % Calculate J1 and I1
            j1(node_2d) = 0.5 * dz * (mu_inv(idx(1)) + mu_inv(idx(end)) + 2 * ...
                mu_crop_sum);
            i1(node_2d) = 0.5 * dz * (z_mu(idx(1)) + z_mu(idx(end)) + 2 * ...
                z_mu_crop_sum);
        end
    end

    %% J and I
    for node_3d = 1:num_nodes_3d  % Parallelize this loop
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

            % Loop over the vertical neighbors, starting from the second one
            for k = 2:length(idx)
                % Compute dz between the current and previous vertical neighbor
                dz = z(idx(k)) - z(idx(k - 1));

                % Get mu for the current and previous neighbors
                mu_inv_current  = 1 / mu(idx(k));
                mu_inv_previous = 1 / mu(idx(k - 1));

                % Get z_mu for the current and previous neighbors
                z_mu_current  = z(idx(k)) / mu(idx(k));
                z_mu_previous = z(idx(k - 1)) / mu(idx(k - 1));

                % For k = 2, calculate the first J and I
                if k == 2
                    j(idx(k)) = 0.5 * dz * (mu_inv_previous + mu_inv_current);
                    i(idx(k)) = 0.5 * dz * (z_mu_previous   + z_mu_current);
                else

                    % Accumulate the sums for mu and z/mu
                    mu_sum   = mu_sum   + mu_inv_previous;
                    z_mu_sum = z_mu_sum + z_mu_previous;

                    % Compute J and I for k > 2 with cumulative sum
                    j(idx(k)) = 0.5 * dz * (mu_inv(idx(1)) + mu_inv_current + 2 * ...
                        mu_sum);
                    i(idx(k)) = 0.5 * dz * (z_mu(idx(1)) + z_mu_current + 2 * z_mu_sum);
                end
            end
        end
    end

    %% R1, R2 and R3
    % Calculate modified rho-weighted J and I values
    rho_j = rho(:) .* j;
    rho_i = rho(:) .* i;

    % R1, R2 and R3 computation (Optimized)
    for node_2d = 1:num_nodes_2d  % Parallelize this loop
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
        idx             = vertical_neighbors(sorted_idx);

        % Ensure there are at least two vertical neighbors to compute dz
        if length(idx) >= 2
            % Compute dz as the difference between the first two z-coordinates
            dz = z(idx(2)) - z(idx(1));

            % Calculate R1, R2, and R3
            r1(node_2d) = 0.5 * dz * (rho_j(idx(1)) + rho_j(idx(end)) + 2 * ...
                sum(rho_j(idx(2:end - 1))));
            r2(node_2d) = 0.5 * dz * (rho_i(idx(1)) + rho_i(idx(end)) + 2 * ...
                sum(rho_i(idx(2:end - 1))));
            r3(node_2d) = 0.5 * dz * (rho(idx(1)) + rho(idx(end)) + 2 * ...
                sum(rho(idx(2:end - 1))));
        end
    end

    %% Update coefficients
    bs_grid_cfd_3d.nodes.cartesian.I  = i;
    bs_grid_cfd_3d.nodes.cartesian.J  = j;
    bs_grid_cfd_2d.nodes.cartesian.J1 = j1;
    bs_grid_cfd_2d.nodes.cartesian.I1 = i1;
    bs_grid_cfd_2d.nodes.cartesian.R1 = r1;
    bs_grid_cfd_2d.nodes.cartesian.R2 = r2;
    bs_grid_cfd_2d.nodes.cartesian.R3 = r3;

end
