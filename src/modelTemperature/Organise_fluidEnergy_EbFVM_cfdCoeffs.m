function [bs_grid_cfd_3d] = ...
    Organise_fluidEnergy_EbFVM_cfdCoeffs(bs_grid_cfd_3d, bs_models)
    % Calculate and assembly coefficients matrices for the solution of the
    % three-dimensional energy equation using the Element-based Finite Volume

    %% Auxilary variables
    df_t = bs_models.modelThermal.T_supply;

    %% Initialise coefficient matrices
    a_t = 0 * bs_grid_cfd_3d.calcMatrices.cfdCoeffs.At;
    b  = 0 * bs_grid_cfd_3d.calcMatrices.cfdCoeffs.B;

    %% Extract transport and source terms at the element nodes
    % Diffusive (conduction) terms at the element nodes
    s_d  = bs_grid_cfd_3d.nodes.sD(:, :, :);
    % Convective (convection) terms at the element nodes
    s_c  = bs_grid_cfd_3d.nodes.sC(:, :, :);
    % Normal squeeze terms at the element nodes
    s_ns = bs_grid_cfd_3d.nodes.sNS(:, :, :);
    % Temporal terms at the element nodes
    s_t  = bs_grid_cfd_3d.nodes.sT(:, :, :);

    %% Extract transport and source properties at elements
    % Element nodes connectivity
    nodes_connec = bs_grid_cfd_3d.volumes.nodesConnec;
    % Diffusive properties
    bd = bs_grid_cfd_3d.elements.BD;
    % Convective properties
    bc = bs_grid_cfd_3d.elements.BC;
    % Source properties
    bs = bs_grid_cfd_3d.elements.BS;
    % Pointers to CFD matrices
    pointers_to_cfd_matrix = bs_grid_cfd_3d.volumes.pointers2CFDMatrix;

    %% Calculate coefficient matrices (loop over 3D grid elements)
    [a_t, b] = Energy_EbFVM_cfdCoeffs_Calc(a_t, b, nodes_connec, bd, bc, bs, ...
        pointers_to_cfd_matrix, s_d, s_c, s_ns, s_t);

    %% Impose boundary conditions
    a_t_bc = a_t;
    b_bc  = b;

    % Fixed thermal boundary condition
    for i_part_bc = 1:bs_grid_cfd_3d.BCs.fixedTemperature.numParts
        for i_node_bc = 1:bs_grid_cfd_3d.BCs.fixedTemperature.parts(i_part_bc, ...
            1).numNodesBC
            node_id = bs_grid_cfd_3d.BCs.fixedTemperature.parts(i_part_bc, ...
                1).nodesID(i_node_bc, 1);
            bc_value = bs_grid_cfd_3d.BCs.fixedTemperature.parts(i_part_bc, ...
                1).bcValues(:, :, i_node_bc);

            a_t_bc(nonzeros(bc_value(3, :)))        = 0;
            a_t_bc(node_id)                        = 1;
            bs_grid_cfd_3d.nodes.T_fluid(node_id, 1) = (bc_value(2, 1) / df_t);

            b_bc(node_id) = (bc_value(2, 1) / df_t);
        end
    end

    % Periodic flow boundary condition
    for i_part_bc = 1:bs_grid_cfd_3d.BCs.periodicFlow.numParts
        for i_node_bc = 1:bs_grid_cfd_3d.BCs.periodicFlow.parts(i_part_bc, 1).numNodesBC
            node_id = bs_grid_cfd_3d.BCs.periodicFlow.parts(i_part_bc, ...
                1).nodesID(i_node_bc, 1);
            bc_value = bs_grid_cfd_3d.BCs.periodicFlow.parts(i_part_bc, ...
                1).bcValues(:, :, ...
                i_node_bc);

            a_t_bc(nonzeros(bc_value(5, :))) = a_t(nonzeros(bc_value(5, :))) + ...
                a_t(nonzeros(bc_value(4, :)));
            b_bc(node_id) = b(node_id) + b(bc_value(4, 1));
        end
    end

    %% Update sparse matrices
    bs_grid_cfd_3d.calcMatrices.cfdCoeffs.At    = a_t;
    bs_grid_cfd_3d.calcMatrices.cfdCoeffs.At_BC = a_t_bc;
    bs_grid_cfd_3d.calcMatrices.cfdCoeffs.B     = b;
    bs_grid_cfd_3d.calcMatrices.cfdCoeffs.B_BC  = b_bc;

end
