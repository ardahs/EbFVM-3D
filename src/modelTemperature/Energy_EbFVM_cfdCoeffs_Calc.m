function [a_t, b] = Energy_EbFVM_cfdCoeffs_Calc(a_t, b, nodes_connec, bd, bc, bs, ...
    pointers_to_cfd_matrix, s_d, s_c, s_ns, s_t)
    % Calculate 3D element coefficients of thermal energy equation with
    % discretised using Element-based Finite Volume

    %% Auxiliary variables
    [num_elements, num_nodes_per_element] = size(nodes_connec);
    ndim = 3;

    %% Initialise thermal fields
    size_ad  = ndim * ndim * num_nodes_per_element;
    size_ac  = ndim * num_nodes_per_element;
    diag_idx = 1:(num_nodes_per_element + 1):(num_nodes_per_element^2);

    %% Re-start coefficient matrices and vector
    a_t = 0 * a_t;
    b  = 0 * b;

    %% Update element properties
    for ielem = 1:num_elements

        % Triangular prism element
        if num_nodes_per_element == 6
            % Diffusive terms
            ad = reshape((bd(:, :, ielem)) * (reshape(permute(s_d(:, :, ...
                nodes_connec(ielem, :)), [3 2 1]), size_ad, 1)), ...
                    num_nodes_per_element, ...
                num_nodes_per_element)';
            % Convective terms
            q_c = (bc(:, :, ielem)) * ...
                (reshape(s_c(nodes_connec(ielem, :), :), size_ac, 1));
            ac = NUIS_tria(q_c);
            % Source terms
            % s_ns: source term components linearly proportional to the transport
            % variable, including parts related to the temporal discretisation
            % sT:  source term components independent of the transport variable,
            % including parts related to the temporal discretisation
            ac(diag_idx) = ac(diag_idx) + (bs(:, :, ielem) .* ...
                (s_ns(nodes_connec(ielem, :))))';
            as          = bs(:, :, ielem) .* s_t(nodes_connec(ielem, :));

            % Hexahdron element
        elseif num_nodes_per_element == 8
            % Diffusive terms
            ad = reshape((bd(:, :, ielem)) * (reshape(permute(s_d(:, :, ...
                nodes_connec(ielem, :)), [3 2 1]), size_ad, 1)), ...
                    num_nodes_per_element, ...
                num_nodes_per_element)';
            % Convective terms
            q_c = (bc(:, :, ielem)) * ...
                (reshape(s_c(nodes_connec(ielem, :), :), size_ac, 1));
            ac = NUIS_hexa(q_c);
            % Source terms
            % s_ns: source term components linearly proportional to the transport
            % variable, including parts related to the temporal discretisation
            % sT:  source term components independent of the transport variable,
            % including parts related to the temporal discretisation
            ac(diag_idx) = ac(diag_idx) + (bs(:, :, ielem) .* ...
                (s_ns(nodes_connec(ielem, :))))';
            as          = bs(:, :, ielem) .* s_t(nodes_connec(ielem, :));
        end

        % Organise terms in the sparse coefficient matrices
        % Attention to the signs (AD + AC or AD - AC; +AS or -AS);
        % they depend on how the diffusion, convection and source terms are arranged to
        % construct the linear system
        a_t(pointers_to_cfd_matrix(:, :, ielem)) = ...
            a_t(pointers_to_cfd_matrix(:, :, ielem)) + ...
            ad + ac;
        b(nodes_connec(ielem, :))           = b(nodes_connec(ielem, :)) + as';

    end

end
