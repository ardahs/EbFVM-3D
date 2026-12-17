function [bs_grid_cfd_2d, bs_grid_cfd_3d] = Energy_EbFVM(bs_models, bs_grid_cfd_2d, ...
    bs_grid_cfd_3d)
    % Solve the thermal problem of a general rigid misaligned journal bearing

    %% Auxiliary variables
    nz   = bs_grid_cfd_3d.ExtrusionNodes.ZNodesFluid;
    df_t = bs_models.modelThermal.T_supply;

    %% Update local fluid flow
    bs_grid_cfd_3d = computeLubricantFlow(bs_grid_cfd_2d, bs_grid_cfd_3d, bs_models);

    %% Update thermal transport properties
    bs_grid_cfd_3d.nodes = EnergyFluid(bs_grid_cfd_2d.nodes, bs_grid_cfd_3d.nodes, ...
        bs_models, nz, bs_grid_cfd_3d);

    %% Update thermal coefficient matrices
    [bs_grid_cfd_3d] = Organise_fluidEnergy_EbFVM_cfdCoeffs(bs_grid_cfd_3d, bs_models);

    %% Solve system of equations
    [a_t_sparse] = MRS2Sparce(bs_grid_cfd_3d.calcMatrices.cfdCoeffs.At_BC, ...
        bs_grid_cfd_3d.calcMatrices.cfdCoeffs.JA, bs_grid_cfd_3d.nodes.numNodes);
    t = a_t_sparse \ bs_grid_cfd_3d.calcMatrices.cfdCoeffs.B_BC';

    %% Update fluid thermal solution
    bs_grid_cfd_3d.nodes.T_fluid = t .* df_t;

end

function [a_p_sparse] = MRS2Sparce(a_p, ja_p, nnodes)
    % **********************************************************************************
    % Converts a Modified Row Storage (MRS) matrix to a MATLAB sparse matrix.
    % Diagonal entries are stored in a_p(1,i); off-diagonal entries are stored
    % in a_p(1,j) with column indices given by ja_p(1,j), for j in the range
    % [ja_p(1,i), ja_p(1,i+1)-1].
    % **********************************************************************************

    %% Initialise storage arrays
    nnzero = (size(a_p, 2) - 1);
    r      = zeros(nnzero, 1);
    c      = zeros(nnzero, 1);
    s      = zeros(nnzero, 1);

    %% Initialise solver
    cont = 0;
    for i = 1:nnodes
        % Diagonal coefficients
        cont      = cont + 1;
        r(cont, 1) = i;
        c(cont, 1) = i;
        s(cont, 1) = a_p(1, i);
        % Non-diagonal coefficients
        for j = ja_p(1, i):(ja_p(1, i + 1) - 1)
            cont      = cont + 1;
            r(cont, 1) = i;
            c(cont, 1) = ja_p(1, j);
            s(cont, 1) = a_p(1, j);
        end
    end

    %% Assemble sparse matrix
    a_p_sparse = sparse(r, c, s, nnodes, nnodes);

end
