function [bs_grid_cfd_2d] = Organise_JFO_EbFVM_cfdCoeffs(bs_models, bs_grid_cfd_2d)
    % Calculate and assembly coefficients matrices for the solution of the
    % generalised Reynolds equation with JFO cavitation model using the
    % Element-based Finite Volume

    %% Auxiliary variables
    df_p    = bs_models.modelBearing.dimensionless.df_p_GRE;

    %% Initialise coefficient matrices
    a_p     = 0 * bs_grid_cfd_2d.calcMatrices.cfdCoeffs.Ap;
    a_theta = 0 * bs_grid_cfd_2d.calcMatrices.cfdCoeffs.Atheta;
    b      = 0 * bs_grid_cfd_2d.calcMatrices.cfdCoeffs.B;

    %% Extract transport and source terms at the element nodes
    % Diffusive (Poiseuille) terms at the element nodes
    s_d  = bs_grid_cfd_2d.nodes.sD(:, :, :);
    % Convective (Couette) terms at the element nodes
    s_c  = bs_grid_cfd_2d.nodes.sC(:, :, :);
    % Translated squeeze terms at the element nodes
    s_ts = bs_grid_cfd_2d.nodes.sTS(:, :, :);
    % Normal squeeze terms at the element nodes
    s_ns = bs_grid_cfd_2d.nodes.sNS(:, :, :);
    % Temporal terms at the element nodes
    s_t  = bs_grid_cfd_2d.nodes.sT(:, :, :);
    % Film fraction at the element nodes
    theta_hydro_prev = bs_grid_cfd_2d.nodes.thetaHydroPrev(:, :, :);

    %% Extract transport and source properties at elements
    % Element nodes connectivity
    nodes_connec = bs_grid_cfd_2d.elements.nodesConnec;
    % Diffusive (Poiseuille) properties
    bd = bs_grid_cfd_2d.elements.BD;
    % Convective (Couette) properties
    bc = bs_grid_cfd_2d.elements.BC;
    % Source properties
    bs = bs_grid_cfd_2d.elements.BS;
    % Pointers to CFD matrices
    pointers_to_cfd_matrix = bs_grid_cfd_2d.elements.pointers2CFDMatrix;

    %% Calculate coefficient matrices (loop over 2D grid elements)
    [a_p, a_theta, b] = JFO_EbFVM_cfdCoeffs_Calc(a_p, a_theta, b, nodes_connec, bd, ...
        bc, ...
        bs, pointers_to_cfd_matrix, s_d, s_c, s_ts, s_ns, s_t, theta_hydro_prev);

    %% Impose boundary conditions
    a_p_bc     = a_p;
    a_theta_bc = a_theta;
    b_bc      = b;

    % Fixed pressure boundary condition
    for i_part_bc = 1:bs_grid_cfd_2d.BCs.fixedPressure.numParts
        for i_node_bc = 1:bs_grid_cfd_2d.BCs.fixedPressure.parts(i_part_bc, ...
            1).numNodesBC
            node_id = bs_grid_cfd_2d.BCs.fixedPressure.parts(i_part_bc, ...
                1).nodesID(i_node_bc, 1);
            bc_value = bs_grid_cfd_2d.BCs.fixedPressure.parts(i_part_bc, ...
                1).bcValues(:, ...
                :, i_node_bc);

            a_p_bc(nonzeros(bc_value(3, :)))       = 0;
            a_p_bc(node_id)                       = 1;
            bs_grid_cfd_2d.nodes.pHydro(node_id, 1) = (bc_value(2, 1) / df_p);

            a_theta_bc(nonzeros(bc_value(3, :)))       = 0;
            a_theta_bc(node_id)                       = 1;
            bs_grid_cfd_2d.nodes.thetaHydro(node_id, 1) = 1;

            b_bc(node_id) = (bc_value(2, 1) / df_p) - 1;
        end
    end

    % Periodic flow boundary condition
    for i_part_bc = 1:bs_grid_cfd_2d.BCs.periodicFlow.numParts
        for i_node_bc = 1:bs_grid_cfd_2d.BCs.periodicFlow.parts(i_part_bc, 1).numNodesBC
            node_id = bs_grid_cfd_2d.BCs.periodicFlow.parts(i_part_bc, ...
                1).nodesID(i_node_bc, 1);
            bc_value = bs_grid_cfd_2d.BCs.periodicFlow.parts(i_part_bc, ...
                1).bcValues(:, :, ...
                i_node_bc);

            a_p_bc(nonzeros(bc_value(5, :))) = a_p(nonzeros(bc_value(5, :))) + ...
                a_p(nonzeros(bc_value(4, :)));
            a_theta_bc(nonzeros(bc_value(5, :))) = ...
                a_theta(nonzeros(bc_value(5, :))) + ...
                a_theta(nonzeros(bc_value(4, :)));
            b_bc(node_id)                      = b(node_id) + b(bc_value(4, 1));
        end
    end

    %% Update sparse matrices
    bs_grid_cfd_2d.calcMatrices.cfdCoeffs.Ap        = a_p;
    bs_grid_cfd_2d.calcMatrices.cfdCoeffs.Ap_BC     = a_p_bc;
    bs_grid_cfd_2d.calcMatrices.cfdCoeffs.Atheta    = a_theta;
    bs_grid_cfd_2d.calcMatrices.cfdCoeffs.Atheta_BC = a_theta_bc;
    bs_grid_cfd_2d.calcMatrices.cfdCoeffs.B         = b;
    bs_grid_cfd_2d.calcMatrices.cfdCoeffs.B_BC      = b_bc;

end
