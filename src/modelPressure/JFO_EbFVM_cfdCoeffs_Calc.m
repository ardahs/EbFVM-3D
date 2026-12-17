function [a_p, a_theta, b] = ...
    JFO_EbFVM_cfdCoeffs_Calc(a_p, a_theta, b, nodes_connec, bd, ...
    bc, bs, pointers_to_cfd_matrix, s_d, s_c, s_ts, s_ns, s_t, theta_hydro_prev)
    % Calculate 2D element coefficients of generalised Reynolds equation with
    % JFO cavitation model discretised using Element-based Finite Volume

    %% Auxiliary variables
    [num_elements, num_nodes_per_element] = size(nodes_connec);

    %% Re-start coefficient matrices and vector
    a_p     = 0 * a_p;
    a_theta = 0 * a_theta;
    b      = 0 * b;

    %% Update element properties
    for ielem = 1:num_elements

        if num_nodes_per_element == 3  % Triangular element
            % Diffusive terms
            ad = reshape((bd(:, :, ielem)) * (reshape( ...
                permute(s_d(:, :, nodes_connec(ielem, :)), [3 2 1]), 12, 1)), 3, 3)';
            % Convective terms
            q_c = (bc(:, :, ielem)) * (reshape(s_c(nodes_connec(ielem, :), :), 6, 1));
            ac = FWUS1_tria1(q_c);
            % Source terms
            ac([1 5 9]) = ac([1 5 9]) + ...
                (bs(:, :, ielem) .* (s_ts(nodes_connec(ielem, ...
                :)) + s_ns(nodes_connec(ielem, :)) + s_t(nodes_connec(ielem, :))))';
            as = -bs(:, :, ielem) .* s_t(nodes_connec(ielem, :)) .* ...
                theta_hydro_prev(nodes_connec(ielem, :), 1);

        elseif num_nodes_per_element == 4  % Quadrangular element
            % Diffusive terms
            ad = reshape((bd(:, :, ielem)) * (reshape( ...
                permute(s_d(:, :, nodes_connec(ielem, :)), [3 2 1]), 16, 1)), 4, 4)';
            % Convective terms
            q_c = (bc(:, :, ielem)) * (reshape(s_c(nodes_connec(ielem, :), :), 8, 1));
            ac = FWUS1_quad1(q_c);
            % Source terms
            ac([1 6 11 16]) = ac([1 6 11 16]) + (bs(:, :, ielem) .* ...
                (s_ts(nodes_connec(ielem, :)) + s_ns(nodes_connec(ielem, :)) + ...
                s_t(nodes_connec(ielem, :))))';
            as = -bs(:, :, ielem) .* s_t(nodes_connec(ielem, :)) .* ...
                theta_hydro_prev(nodes_connec(ielem, :), 1);
        end

        % Organise terms in the sparse coefficient matrices
        a_p(pointers_to_cfd_matrix(:, :, ielem)) = ...
            a_p(pointers_to_cfd_matrix(:, :, ielem)) + ad;
        a_theta(pointers_to_cfd_matrix(:, :, ielem)) = ...
            a_theta(pointers_to_cfd_matrix(:, :, ielem)) + ac;
        b(nodes_connec(ielem, :)) = b(nodes_connec(ielem, :)) + as';

    end

end
